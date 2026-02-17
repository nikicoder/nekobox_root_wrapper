# Run NekoBox (nekoray) as root
To use the traffic splitting mechanism, tun mode must be run as root. This script implements a wrapper prepared for running nekoray (NekoBox) https://github.com/MatsuriDayo/nekoray via pkexec.

# Setup
1. Install pkexec
2. Copy wrapper.sh -> /usr/local/sbin/
3. Rename /usr/local/sbin/wrapper.sh to your_vpn_name. For runs like "pkexec your_vpn_name".
4. chmod +x /usr/local/sbin/your_vpn_name 
5. hash -r (optional, from non root shell)
6. Update shortcut or use pkexec your_vpn_name

# Запуск NekoBox (nekoray) из под root
Для работы механизма разделения трафика по процессам необходим запуск tun-режима от суперпользователя (root). Данный скрипт реализует обертку, подготовленную для запуска nekoray (NekoBox) https://github.com/MatsuriDayo/nekoray через pkexec

# Установка
1. Установите пакет pkexec
2. Скопируйте wrapper.sh -> /usr/local/sbin/
3. Переименуйте /usr/local/sbin/wrapper.sh в your_vpn_name (или другое по-вкусу). Это для вызовов типа "pkexec your_vpn_name"
4. chmod +x /usr/local/sbin/your_vpn_name 
5. hash -r (опционаьлно, в консоли пользователя, не root-а)
6. Исправьте запуск приложения в ярлыке или в консоли используйте pkexec your_vpn_name
