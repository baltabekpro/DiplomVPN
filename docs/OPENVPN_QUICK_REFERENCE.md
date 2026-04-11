# OpenVPN - Краткая справка

Быстрый справочник по управлению OpenVPN сервером.

---

## 🚀 Управление сервисом

```bash
# Запустить
sudo systemctl start openvpn-server@server

# Остановить
sudo systemctl stop openvpn-server@server

# Перезапустить
sudo systemctl restart openvpn-server@server

# Статус
sudo systemctl status openvpn-server@server

# Включить автозапуск
sudo systemctl enable openvpn-server@server

# Отключить автозапуск
sudo systemctl disable openvpn-server@server
```

---

## 📊 Мониторинг

```bash
# Просмотреть логи в реальном времени
sudo tail -f /var/log/openvpn/server.log

# Просмотреть последние 50 строк логов
sudo tail -50 /var/log/openvpn/server.log

# Просмотреть логи через journalctl
sudo journalctl -u openvpn-server@server -f

# Статус подключений
sudo cat /var/log/openvpn/server-status.log

# Подключенные клиенты
sudo grep "CLIENT_LIST" /var/log/openvpn/server-status.log

# Количество подключенных клиентов
sudo grep "CLIENT_LIST" /var/log/openvpn/server-status.log | wc -l
```

---

## 🔍 Проверка состояния

```bash
# Проверить интерфейс tun0
ip addr show tun0

# Проверить маршруты VPN
ip route | grep tun0

# Проверить прослушиваемый порт
sudo netstat -tulpn | grep 1194

# Проверить процесс OpenVPN
ps aux | grep openvpn

# Проверить использование ресурсов
top -p $(pgrep openvpn)
```

---

## 🔐 Управление сертификатами

```bash
# Перейти в директорию Easy-RSA
cd ~/openvpn-ca/easy-rsa

# Создать новый клиентский сертификат
./easyrsa gen-req <client_name> nopass
./easyrsa sign-req client <client_name>

# Отозвать сертификат
./easyrsa revoke <client_name>
./easyrsa gen-crl

# Проверить срок действия сертификата
openssl x509 -in pki/issued/server.crt -noout -dates

# Просмотреть информацию о сертификате
openssl x509 -in pki/issued/server.crt -noout -text

# Список всех сертификатов
cat pki/index.txt
```

---

## 📝 Создание клиентской конфигурации

```bash
# Использовать скрипт генерации
~/openvpn-ca/generate-client-config.sh <client_name>

# Просмотреть созданную конфигурацию
cat ~/openvpn-clients/<client_name>.ovpn

# Скопировать на локальную машину (выполнить на локальной машине)
scp ali@94.131.92.101:~/openvpn-clients/<client_name>.ovpn .
```

---

## 🔥 Firewall

```bash
# Проверить правила для OpenVPN
sudo iptables -L INPUT -v -n | grep 1194

# Проверить FORWARD правила
sudo iptables -L FORWARD -v -n | grep tun0

# Проверить NAT правила
sudo iptables -t nat -L -v -n | grep 10.8.0

# Добавить правило для OpenVPN
sudo iptables -A INPUT -p udp --dport 1194 -j ACCEPT

# Добавить FORWARD правила
sudo iptables -A FORWARD -i tun0 -o eth0 -j ACCEPT
sudo iptables -A FORWARD -i eth0 -o tun0 -m state --state ESTABLISHED,RELATED -j ACCEPT

# Добавить NAT
sudo iptables -t nat -A POSTROUTING -s 10.8.0.0/24 -o eth0 -j MASQUERADE

# Сохранить правила
sudo iptables-save | sudo tee /etc/iptables/rules.v4
```

---

## 🌐 Сеть

```bash
# Проверить IP forwarding
cat /proc/sys/net/ipv4/ip_forward

# Включить IP forwarding
sudo sysctl -w net.ipv4.ip_forward=1

# Сделать постоянным
echo "net.ipv4.ip_forward=1" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p

# Проверить все сетевые интерфейсы
ip addr show

# Проверить маршрутизацию
ip route show
```

---

## 🛠️ Тестирование

```bash
# Тест конфигурации (не запускает сервер)
sudo openvpn --config /etc/openvpn/server/server.conf --verb 5

# Проверить синтаксис конфигурации
sudo openvpn --config /etc/openvpn/server/server.conf --test-crypto

# Ping VPN сервера с клиента
ping 10.8.0.1

# Traceroute через VPN
traceroute -n 10.128.0.19

# Проверить доступ к локальной сети
ping 10.128.0.19
```

---

## 💾 Резервное копирование

```bash
# Создать бэкап PKI
tar -czf ~/openvpn-backups/openvpn-pki-$(date +%Y%m%d).tar.gz \
    -C ~/openvpn-ca/easy-rsa pki

# Сохранить конфигурацию
sudo cp /etc/openvpn/server/server.conf ~/openvpn-backups/

# Сохранить firewall правила
sudo iptables-save > ~/openvpn-backups/iptables-$(date +%Y%m%d).txt

# Создать полный бэкап
tar -czf ~/openvpn-backups/openvpn-full-$(date +%Y%m%d).tar.gz \
    ~/openvpn-ca \
    ~/openvpn-clients \
    /etc/openvpn/server/server.conf
```

---

## 🔧 Решение проблем

```bash
# Детальные логи systemd
sudo journalctl -u openvpn-server@server -n 100 --no-pager

# Проверить ошибки в конфигурации
sudo openvpn --config /etc/openvpn/server/server.conf --verb 5 2>&1 | grep -i error

# Проверить права доступа к файлам
ls -la /etc/openvpn/server/

# Проверить что порт не занят
sudo lsof -i :1194

# Убить зависший процесс
sudo pkill -9 openvpn

# Очистить логи
sudo truncate -s 0 /var/log/openvpn/server.log
```

---

## 📈 Статистика

```bash
# Статистика интерфейса tun0
ip -s link show tun0

# Количество пакетов через VPN
cat /proc/net/dev | grep tun0

# Connection tracking для VPN
sudo cat /proc/net/nf_conntrack | grep 10.8.0

# Использование памяти
ps aux | grep openvpn | awk '{print $6}'

# Время работы сервиса
systemctl show openvpn-server@server --property=ActiveEnterTimestamp
```

---

## 📂 Важные файлы и директории

```
/etc/openvpn/server/
├── server.conf          # Конфигурация сервера
├── ca.crt              # CA сертификат
├── server.crt          # Серверный сертификат
├── server.key          # Серверный приватный ключ
└── dh.pem              # Diffie-Hellman параметры

/var/log/openvpn/
├── server.log          # Основной лог
└── server-status.log   # Статус подключений

~/openvpn-ca/easy-rsa/pki/
├── ca.crt              # CA сертификат
├── issued/             # Выпущенные сертификаты
├── private/            # Приватные ключи
└── dh.pem              # DH параметры

~/openvpn-clients/
└── *.ovpn              # Клиентские конфигурации
```

---

## 🔑 Параметры конфигурации

| Параметр | Значение | Файл |
|----------|----------|------|
| Порт | 1194 | server.conf |
| Протокол | UDP | server.conf |
| VPN подсеть | 10.8.0.0/24 | server.conf |
| Шифрование | AES-256-GCM | server.conf |
| Аутентификация | SHA256 | server.conf |
| Сжатие | LZ4-v2 | server.conf |
| Max клиентов | 50 | server.conf |
| Keepalive | 10/120 | server.conf |

---

## 🆘 Быстрая помощь

### Сервис не запускается
```bash
sudo journalctl -u openvpn-server@server -n 50
sudo openvpn --config /etc/openvpn/server/server.conf --verb 5
```

### Клиенты не подключаются
```bash
sudo netstat -tulpn | grep 1194
sudo iptables -L INPUT -v -n | grep 1194
sudo tail -50 /var/log/openvpn/server.log
```

### Нет доступа к сети
```bash
cat /proc/sys/net/ipv4/ip_forward
sudo iptables -t nat -L -v -n
sudo iptables -L FORWARD -v -n
```

### Высокая нагрузка
```bash
top -p $(pgrep openvpn)
sudo grep "CLIENT_LIST" /var/log/openvpn/server-status.log | wc -l
```

---

## 📞 Контакты и ссылки

- **Официальная документация:** https://openvpn.net/community-resources/
- **Man страница:** `man openvpn`
- **Форум:** https://forums.openvpn.net/
- **GitHub:** https://github.com/OpenVPN/openvpn

---

**Последнее обновление:** 11 апреля 2026
