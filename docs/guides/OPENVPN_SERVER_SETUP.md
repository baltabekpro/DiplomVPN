# Полное руководство по настройке OpenVPN сервера

**Дата:** 11 апреля 2026  
**Сервер:** Ubuntu 24.04 LTS  
**IP:** 94.131.92.101 (внешний), 10.128.0.19 (внутренний)  
**Статус:** ✅ Настроен и запущен

---

## 📋 Содержание

1. [Предварительные требования](#предварительные-требования)
2. [Установка OpenVPN и Easy-RSA](#установка-openvpn-и-easy-rsa)
3. [Настройка PKI (Public Key Infrastructure)](#настройка-pki)
4. [Создание сертификатов](#создание-сертификатов)
5. [Конфигурация OpenVPN сервера](#конфигурация-openvpn-сервера)
6. [Настройка firewall](#настройка-firewall)
7. [Запуск и проверка](#запуск-и-проверка)
8. [Создание клиентских конфигураций](#создание-клиентских-конфигураций)
9. [Мониторинг и обслуживание](#мониторинг-и-обслуживание)
10. [Решение проблем](#решение-проблем)

---

## Предварительные требования

### Системные требования
- Ubuntu 24.04 LTS (или совместимая версия)
- Минимум 1 GB RAM
- Минимум 10 GB свободного места на диске
- Root или sudo доступ
- Статический IP адрес или DDNS

### Сетевые требования
- Открытый порт 1194/UDP (или альтернативный)
- IP forwarding должен быть включен
- Доступ к интернету для установки пакетов

---

## Установка OpenVPN и Easy-RSA

### Шаг 1: Обновление системы

```bash
sudo apt update
sudo apt upgrade -y
```

### Шаг 2: Установка пакетов

```bash
# Установить OpenVPN
sudo apt install -y openvpn

# Установить Easy-RSA для управления сертификатами
sudo apt install -y easy-rsa

# Проверить установку
openvpn --version
```

**Ожидаемый вывод:**
```
OpenVPN 2.6.x x86_64-pc-linux-gnu
```

---

## Настройка PKI

### Шаг 1: Создание директории для CA

```bash
# Создать директорию
mkdir -p ~/openvpn-ca
cd ~/openvpn-ca

# Скопировать Easy-RSA
cp -r /usr/share/easy-rsa ./
cd easy-rsa
```

### Шаг 2: Инициализация PKI

```bash
# Инициализировать PKI
./easyrsa init-pki
```

**Ожидаемый вывод:**
```
init-pki complete; you may now create a CA or requests.
Your newly created PKI dir is: /home/ali/openvpn-ca/easy-rsa/pki
```

### Шаг 3: Настройка переменных (опционально)

```bash
# Создать файл vars для автоматизации
cat > vars << 'EOF'
set_var EASYRSA_REQ_COUNTRY    "RU"
set_var EASYRSA_REQ_PROVINCE   "Moscow"
set_var EASYRSA_REQ_CITY       "Moscow"
set_var EASYRSA_REQ_ORG        "MyCompany"
set_var EASYRSA_REQ_EMAIL      "admin@example.com"
set_var EASYRSA_REQ_OU         "IT Department"
set_var EASYRSA_KEY_SIZE       2048
set_var EASYRSA_CA_EXPIRE      3650
set_var EASYRSA_CERT_EXPIRE    3650
EOF
```

---

## Создание сертификатов

### Шаг 1: Создание CA (Certificate Authority)

```bash
# Создать CA без пароля (для автоматизации)
./easyrsa build-ca nopass
```

**Запрос:** Common Name (CN)  
**Ответ:** `Firewall-CA` (или любое имя)

**Результат:**
- Создан файл: `pki/ca.crt` (публичный сертификат CA)
- Создан файл: `pki/private/ca.key` (приватный ключ CA)

### Шаг 2: Создание серверного сертификата

```bash
# Создать запрос на сертификат сервера
./easyrsa gen-req server nopass

# Подписать сертификат сервера
./easyrsa sign-req server server
```

**Запрос подтверждения:** Type 'yes' to continue  
**Ответ:** `yes`

**Результат:**
- Создан файл: `pki/issued/server.crt` (серверный сертификат)
- Создан файл: `pki/private/server.key` (серверный приватный ключ)

### Шаг 3: Создание Diffie-Hellman параметров

```bash
# Генерация DH параметров (может занять несколько минут)
./easyrsa gen-dh
```

**Время выполнения:** 2-5 минут

**Результат:**
- Создан файл: `pki/dh.pem`

### Шаг 4: Создание клиентских сертификатов

```bash
# Создать сертификат для первого клиента
./easyrsa gen-req client1 nopass
./easyrsa sign-req client client1

# Создать сертификат для второго клиента
./easyrsa gen-req ivanov_a nopass
./easyrsa sign-req client ivanov_a

# Создать сертификат для третьего клиента
./easyrsa gen-req oralbayev_b nopass
./easyrsa sign-req client oralbayev_b
```

**Результат для каждого клиента:**
- `pki/issued/<client_name>.crt`
- `pki/private/<client_name>.key`

### Шаг 5: Проверка созданных сертификатов

```bash
# Просмотреть все сертификаты
ls -la pki/issued/

# Просмотреть все приватные ключи
ls -la pki/private/

# Проверить информацию о сертификате
openssl x509 -in pki/issued/server.crt -noout -text
```

---

## Конфигурация OpenVPN сервера

### Шаг 1: Копирование сертификатов

```bash
# Создать директорию для серверных файлов
sudo mkdir -p /etc/openvpn/server

# Скопировать необходимые файлы
sudo cp ~/openvpn-ca/easy-rsa/pki/ca.crt /etc/openvpn/server/
sudo cp ~/openvpn-ca/easy-rsa/pki/issued/server.crt /etc/openvpn/server/
sudo cp ~/openvpn-ca/easy-rsa/pki/private/server.key /etc/openvpn/server/
sudo cp ~/openvpn-ca/easy-rsa/pki/dh.pem /etc/openvpn/server/

# Проверить скопированные файлы
ls -la /etc/openvpn/server/
```

**Ожидаемый вывод:**
```
-rw------- 1 root root 1204 Apr 11 18:28 ca.crt
-rw------- 1 root root  424 Apr 11 18:28 dh.pem
-rw------- 1 root root 4595 Apr 11 18:28 server.crt
-rw------- 1 root root 1704 Apr 11 18:28 server.key
```

### Шаг 2: Создание конфигурационного файла

```bash
# Создать конфигурацию сервера
sudo nano /etc/openvpn/server/server.conf
```

**Содержимое файла `/etc/openvpn/server/server.conf`:**

```ini
# Порт и протокол
port 1194
proto udp
dev tun

# Сертификаты и ключи
ca ca.crt
cert server.crt
key server.key
dh dh.pem

# VPN подсеть (сервер будет 10.8.0.1)
server 10.8.0.0 255.255.255.0

# Маршруты для клиентов (доступ к локальной сети)
push "route 10.128.0.0 255.255.255.0"

# DNS серверы для клиентов
push "dhcp-option DNS 8.8.8.8"
push "dhcp-option DNS 8.8.4.4"

# Разрешить трафик между клиентами
client-to-client

# Keepalive (проверка соединения)
# ping каждые 10 секунд, таймаут 120 секунд
keepalive 10 120

# Сжатие данных
compress lz4-v2
push "compress lz4-v2"

# Шифрование
cipher AES-256-GCM
auth SHA256

# Логирование
log-append /var/log/openvpn/server.log
status /var/log/openvpn/server-status.log
verb 3

# Сохранять ключи и tun при перезапуске
persist-key
persist-tun

# Максимальное количество клиентов
max-clients 50

# Запуск от непривилегированного пользователя
user nobody
group nogroup
```

### Шаг 3: Создание директории для логов

```bash
# Создать директорию
sudo mkdir -p /var/log/openvpn

# Установить права
sudo chown -R root:root /var/log/openvpn
sudo chmod 755 /var/log/openvpn
```

### Шаг 4: Включение IP forwarding

```bash
# Проверить текущее значение
cat /proc/sys/net/ipv4/ip_forward

# Включить IP forwarding
sudo sysctl -w net.ipv4.ip_forward=1

# Сделать постоянным
echo "net.ipv4.ip_forward=1" | sudo tee -a /etc/sysctl.conf

# Применить изменения
sudo sysctl -p
```

---

## Настройка firewall

### Шаг 1: Разрешить OpenVPN порт

```bash
# Разрешить входящий UDP на порт 1194
sudo iptables -A INPUT -p udp --dport 1194 -j ACCEPT

# Разрешить входящий TCP на порт 1194 (опционально)
sudo iptables -A INPUT -p tcp --dport 1194 -j ACCEPT
```

### Шаг 2: Настроить FORWARD правила

```bash
# Разрешить трафик между VPN и локальной сетью
sudo iptables -A FORWARD -i tun0 -o eth0 -j ACCEPT
sudo iptables -A FORWARD -i eth0 -o tun0 -m state --state ESTABLISHED,RELATED -j ACCEPT
```

### Шаг 3: Настроить NAT для VPN клиентов

```bash
# Добавить MASQUERADE для VPN подсети
sudo iptables -t nat -A POSTROUTING -s 10.8.0.0/24 -o eth0 -j MASQUERADE
```

### Шаг 4: Сохранить правила

```bash
# Сохранить правила iptables
sudo iptables-save | sudo tee /etc/iptables/rules.v4

# Или использовать iptables-persistent
sudo apt install -y iptables-persistent
sudo netfilter-persistent save
```

---

## Запуск и проверка

### Шаг 1: Запуск OpenVPN сервера

```bash
# Включить автозапуск
sudo systemctl enable openvpn-server@server

# Запустить сервис
sudo systemctl start openvpn-server@server

# Проверить статус
sudo systemctl status openvpn-server@server
```

**Ожидаемый вывод:**
```
● openvpn-server@server.service - OpenVPN service for server
     Loaded: loaded (/usr/lib/systemd/system/openvpn-server@.service; enabled)
     Active: active (running) since Sat 2026-04-11 18:28:35 UTC
     Status: "Initialization Sequence Completed"
```

### Шаг 2: Проверка интерфейса tun0

```bash
# Проверить что создался интерфейс tun0
ip addr show tun0
```

**Ожидаемый вывод:**
```
16: tun0: <POINTOPOINT,MULTICAST,NOARP,UP,LOWER_UP> mtu 1500
    inet 10.8.0.1 peer 10.8.0.2/32 scope global tun0
```

### Шаг 3: Проверка прослушиваемого порта

```bash
# Проверить что OpenVPN слушает порт 1194
sudo netstat -tulpn | grep 1194
```

**Ожидаемый вывод:**
```
udp  0  0  0.0.0.0:1194  0.0.0.0:*  37351/openvpn
```

### Шаг 4: Проверка логов

```bash
# Просмотреть логи сервера
sudo tail -50 /var/log/openvpn/server.log

# Просмотреть статус подключений
sudo cat /var/log/openvpn/server-status.log
```

**Ключевые строки в логах:**
```
Initialization Sequence Completed
UDPv4 link local (bound): [AF_INET][undef]:1194
TUN/TAP device tun0 opened
IFCONFIG POOL IPv4: base=10.8.0.4 size=62
```

### Шаг 5: Проверка маршрутизации

```bash
# Проверить маршруты
ip route | grep tun0

# Проверить NAT правила
sudo iptables -t nat -L -n -v | grep 10.8.0.0
```

---

## Создание клиентских конфигураций

### Шаг 1: Создание скрипта генерации

```bash
# Создать директорию для клиентских конфигов
mkdir -p ~/openvpn-clients

# Создать скрипт генерации
nano ~/openvpn-ca/generate-client-config.sh
```

**Содержимое скрипта:**

```bash
#!/bin/bash
# Генерация .ovpn файла для клиента

CLIENT_NAME=$1

if [ -z "$CLIENT_NAME" ]; then
    echo "Использование: $0 <имя_клиента>"
    exit 1
fi

OUTPUT_DIR=~/openvpn-clients
CA_CERT=~/openvpn-ca/easy-rsa/pki/ca.crt
CLIENT_CERT=~/openvpn-ca/easy-rsa/pki/issued/${CLIENT_NAME}.crt
CLIENT_KEY=~/openvpn-ca/easy-rsa/pki/private/${CLIENT_NAME}.key

if [ ! -f "$CLIENT_CERT" ]; then
    echo "Ошибка: Сертификат не найден: $CLIENT_CERT"
    exit 1
fi

cat > $OUTPUT_DIR/${CLIENT_NAME}.ovpn <<EOF
client
dev tun
proto udp
remote 94.131.92.101 1194
resolv-retry infinite
nobind
persist-key
persist-tun
cipher AES-256-GCM
auth SHA256
compress lz4-v2
verb 3

<ca>
$(cat $CA_CERT)
</ca>

<cert>
$(openssl x509 -in $CLIENT_CERT)
</cert>

<key>
$(cat $CLIENT_KEY)
</key>
EOF

echo "[+] Конфигурация создана: $OUTPUT_DIR/${CLIENT_NAME}.ovpn"
```

### Шаг 2: Генерация конфигураций

```bash
# Сделать скрипт исполняемым
chmod +x ~/openvpn-ca/generate-client-config.sh

# Создать конфигурации для всех клиентов
~/openvpn-ca/generate-client-config.sh client1
~/openvpn-ca/generate-client-config.sh ivanov_a
~/openvpn-ca/generate-client-config.sh oralbayev_b

# Проверить созданные файлы
ls -lh ~/openvpn-clients/
```

### Шаг 3: Передача конфигураций клиентам

```bash
# Просмотреть содержимое конфига
cat ~/openvpn-clients/client1.ovpn

# Скопировать файл на локальную машину (с локальной машины)
scp ali@94.131.92.101:~/openvpn-clients/client1.ovpn .
```

---

## Мониторинг и обслуживание

### Просмотр подключенных клиентов

```bash
# Просмотреть статус подключений
sudo cat /var/log/openvpn/server-status.log

# Просмотреть активные соединения
sudo grep "CLIENT_LIST" /var/log/openvpn/server-status.log
```

### Просмотр логов в реальном времени

```bash
# Следить за логами
sudo tail -f /var/log/openvpn/server.log

# Фильтровать только подключения
sudo tail -f /var/log/openvpn/server.log | grep -E "CONNECT|DISCONNECT"
```

### Перезапуск сервиса

```bash
# Перезапустить OpenVPN
sudo systemctl restart openvpn-server@server

# Проверить статус после перезапуска
sudo systemctl status openvpn-server@server
```

### Остановка сервиса

```bash
# Остановить OpenVPN
sudo systemctl stop openvpn-server@server

# Отключить автозапуск
sudo systemctl disable openvpn-server@server
```

### Проверка производительности

```bash
# Проверить использование ресурсов
top -p $(pgrep openvpn)

# Проверить статистику интерфейса
ip -s link show tun0

# Проверить количество соединений
sudo cat /proc/net/nf_conntrack | grep 10.8.0 | wc -l
```

---

## Решение проблем

### Проблема: Сервис не запускается

**Проверка:**
```bash
# Просмотреть детальные логи
sudo journalctl -u openvpn-server@server -n 50

# Проверить конфигурацию
sudo openvpn --config /etc/openvpn/server/server.conf --verb 5
```

**Возможные причины:**
- Отсутствуют файлы сертификатов
- Неправильные права доступа
- Ошибки в конфигурации
- Порт уже занят

### Проблема: Клиенты не могут подключиться

**Проверка:**
```bash
# Проверить что порт открыт
sudo netstat -tulpn | grep 1194

# Проверить firewall
sudo iptables -L INPUT -v -n | grep 1194

# Проверить логи
sudo tail -50 /var/log/openvpn/server.log
```

**Возможные причины:**
- Firewall блокирует порт
- Неправильный IP в клиентской конфигурации
- Проблемы с сертификатами
- Сетевые проблемы

### Проблема: Клиенты подключаются, но нет доступа к сети

**Проверка:**
```bash
# Проверить IP forwarding
cat /proc/sys/net/ipv4/ip_forward

# Проверить NAT правила
sudo iptables -t nat -L -n -v

# Проверить FORWARD правила
sudo iptables -L FORWARD -v -n
```

**Решение:**
```bash
# Включить IP forwarding
sudo sysctl -w net.ipv4.ip_forward=1

# Добавить NAT правило
sudo iptables -t nat -A POSTROUTING -s 10.8.0.0/24 -o eth0 -j MASQUERADE

# Добавить FORWARD правила
sudo iptables -A FORWARD -i tun0 -o eth0 -j ACCEPT
sudo iptables -A FORWARD -i eth0 -o tun0 -m state --state ESTABLISHED,RELATED -j ACCEPT
```

### Проблема: Высокая нагрузка на CPU

**Проверка:**
```bash
# Проверить нагрузку
top -p $(pgrep openvpn)

# Проверить количество клиентов
sudo grep "CLIENT_LIST" /var/log/openvpn/server-status.log | wc -l
```

**Решение:**
- Отключить сжатие (закомментировать `compress`)
- Использовать более быстрый шифр (например, `AES-128-GCM`)
- Увеличить ресурсы сервера

### Проблема: Сертификаты истекли

**Проверка:**
```bash
# Проверить срок действия сертификата
openssl x509 -in /etc/openvpn/server/server.crt -noout -dates
```

**Решение:**
```bash
# Перевыпустить сертификат
cd ~/openvpn-ca/easy-rsa
./easyrsa renew server nopass

# Скопировать новый сертификат
sudo cp pki/issued/server.crt /etc/openvpn/server/

# Перезапустить сервис
sudo systemctl restart openvpn-server@server
```

---

## Резервное копирование

### Что нужно сохранять

```bash
# Создать директорию для бэкапов
mkdir -p ~/openvpn-backups

# Создать архив с сертификатами
tar -czf ~/openvpn-backups/openvpn-pki-$(date +%Y%m%d).tar.gz \
    -C ~/openvpn-ca/easy-rsa pki

# Сохранить конфигурацию сервера
sudo cp /etc/openvpn/server/server.conf ~/openvpn-backups/

# Сохранить правила firewall
sudo iptables-save > ~/openvpn-backups/iptables-$(date +%Y%m%d).txt
```

### Восстановление из бэкапа

```bash
# Распаковать PKI
tar -xzf ~/openvpn-backups/openvpn-pki-YYYYMMDD.tar.gz \
    -C ~/openvpn-ca/easy-rsa/

# Восстановить конфигурацию
sudo cp ~/openvpn-backups/server.conf /etc/openvpn/server/

# Скопировать сертификаты
sudo cp ~/openvpn-ca/easy-rsa/pki/ca.crt /etc/openvpn/server/
sudo cp ~/openvpn-ca/easy-rsa/pki/issued/server.crt /etc/openvpn/server/
sudo cp ~/openvpn-ca/easy-rsa/pki/private/server.key /etc/openvpn/server/
sudo cp ~/openvpn-ca/easy-rsa/pki/dh.pem /etc/openvpn/server/

# Перезапустить сервис
sudo systemctl restart openvpn-server@server
```

---

## Параметры конфигурации

### Текущая конфигурация

| Параметр | Значение | Описание |
|----------|----------|----------|
| **Порт** | 1194 | UDP порт для подключений |
| **Протокол** | UDP | Быстрее чем TCP |
| **VPN подсеть** | 10.8.0.0/24 | Подсеть для VPN клиентов |
| **Сервер IP** | 10.8.0.1 | IP адрес VPN сервера |
| **Клиенты IP** | 10.8.0.4-10.8.0.65 | Пул адресов для клиентов |
| **Шифрование** | AES-256-GCM | Современный AEAD шифр |
| **Аутентификация** | SHA256 | Хеш-функция |
| **Сжатие** | LZ4-v2 | Быстрое сжатие |
| **Keepalive** | 10/120 | Ping каждые 10 сек, таймаут 120 сек |
| **Max клиентов** | 50 | Максимум одновременных подключений |

---

## Полезные команды

```bash
# Проверить статус
sudo systemctl status openvpn-server@server

# Просмотреть логи
sudo journalctl -u openvpn-server@server -f

# Перезапустить
sudo systemctl restart openvpn-server@server

# Проверить подключенных клиентов
sudo cat /var/log/openvpn/server-status.log

# Проверить интерфейс
ip addr show tun0

# Проверить маршруты
ip route | grep tun

# Проверить firewall
sudo iptables -L -v -n | grep -E "1194|tun0"

# Проверить NAT
sudo iptables -t nat -L -v -n

# Тест конфигурации
sudo openvpn --config /etc/openvpn/server/server.conf --verb 5
```

---

## Заключение

OpenVPN сервер успешно настроен и запущен на сервере 94.131.92.101.

### ✅ Что настроено:
- PKI инфраструктура с CA
- Серверные и клиентские сертификаты
- OpenVPN сервер на порту 1194/UDP
- Firewall правила для VPN трафика
- NAT для доступа VPN клиентов к локальной сети
- Логирование и мониторинг

### 📊 Статус:
- **Сервис:** ✅ Активен и работает
- **Интерфейс tun0:** ✅ Создан (10.8.0.1)
- **Порт 1194/UDP:** ✅ Прослушивается
- **Firewall:** ✅ Настроен
- **IP Forwarding:** ✅ Включен
- **NAT:** ✅ Работает

### 📝 Следующие шаги:
1. Передать клиентские конфигурации пользователям
2. Протестировать подключение с клиентских машин
3. Настроить мониторинг подключений
4. Создать регулярные бэкапы конфигурации

---

**Автор:** Системный администратор  
**Дата создания:** 11 апреля 2026  
**Версия документа:** 1.0
