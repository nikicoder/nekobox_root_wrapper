#!/bin/bash

# Получаем UID исходного пользователя (запустившего pkexec)
if [ -n "$PKEXEC_UID" ]; then
    USER_UID="$PKEXEC_UID"
else
    # Запасной вариант (можно изменить на свой UID)
    USER_UID=1000
fi

# Определяем домашнюю папку пользователя
USER_HOME=$(getent passwd "$USER_UID" | cut -d: -f6)
export HOME="$USER_HOME"

# Определяем DISPLAY
# 2. Пытаемся получить через loginctl (systemd)
if command -v loginctl >/dev/null 2>&1; then
    # Получаем ID первой активной сессии текущего пользователя
    SESSION_ID=$(loginctl list-sessions --no-legend | awk -v uid="$USER_UID" '$2 == uid {print $1; exit}')
    if [ -n "$SESSION_ID" ]; then
        DISPLAY=$(loginctl show-session "$SESSION_ID" -p Display --value)
        if [ -n "$DISPLAY" ]; then
            echo "DISPLAY from loginctl: $DISPLAY"
            export DISPLAY
        fi
    fi
fi

# Fallback: ищем сокеты X11, принадлежащие текущему пользователю
if [ -z "$DISPLAY" ]; then
    for socket in /tmp/.X11-unix/X*; do
        [ -e "$socket" ] || continue
        # Получаем UID владельца сокета (работает в Linux с coreutils)
        socket_uid=$(stat -c %u "$socket" 2>/dev/null)
        if [ "$socket_uid" = "$USER_UID" ]; then
            display_num=$(echo "$socket" | sed 's|/tmp/.X11-unix/X||')
            DISPLAY=":$display_num"
            echo "DISPLAY from socket owner: $DISPLAY"
            export DISPLAY
        fi
    done
fi

# Если ничего не нашли — последний резерв по наличию сокетов
if [ -z "$DISPLAY" ]; then
    if [ -e "/tmp/.X11-unix/X0" ]; then
        DISPLAY=":0"
    elif [ -e "/tmp/.X11-unix/X1" ]; then
        DISPLAY=":1"
    else
        DISPLAY=":0"   # значение по умолчанию
    fi
    echo "DISPLAY fallback: $DISPLAY"
fi

# Если не определился дисплей тогда выход
if [ -z "$DISPLAY" ]; then
    echo "Не удалось опледелить дисплей"  >&2
    exit 1
fi

export DISPLAY

# Определяем XAUTHORITY
# Сначала ищем стандартный .Xauthority в домашней папке
if [ -f "$USER_HOME/.Xauthority" ]; then
    export XAUTHORITY="$USER_HOME/.Xauthority"
else
    # Ищем временный файл xauth в /run/user/UID (часто используется в KDE/Plasma)
    XAUTH_FILE=$(find "/run/user/$USER_UID" -maxdepth 1 -name 'xauth_*' -printf '%T@ %p\n' 2>/dev/null | sort -n | tail -1 | cut -d' ' -f2-)
    if [ -n "$XAUTH_FILE" ] && [ -f "$XAUTH_FILE" ]; then
        export XAUTHORITY="$XAUTH_FILE"
    else
        # Если ничего не нашли, убираем переменную — возможно, X11 допускает локальные соединения
        echo "Не удалось определить XAUTHORITY" >&2
        exit 1
    fi
fi

# Создаем runtime директорию, если её нет
export XDG_RUNTIME_DIR="/run/user/0"
if [ ! -d "$XDG_RUNTIME_DIR" ]; then
    mkdir -p "$XDG_RUNTIME_DIR"
    chmod 0700 "$XDG_RUNTIME_DIR"
fi


export PATH="/opt/nekoray:/usr/sbin:/usr/bin:/sbin:/bin"
/opt/nekoray/nekobox -appdata
