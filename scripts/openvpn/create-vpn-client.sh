#!/bin/bash

# Скрипт для создания VPN клиента
# Использование: ./create-vpn-client.sh имя_клиента

set -e

# Проверка аргументов
if [ -z "$1" ]; then
    echo "Использование: $0 имя_клиента"
    echo "Пример: $0 ivanov"
    exit 1
fi

CLIENT_NAME="$1"
EASY_RSA_DIR="$HOME/openvpn-ca/easy-rsa"
CLIENT_DIR="$HOME/openvpn-clients"
SERVER_IP="94.131.92.101"

echo "[*] Создание VPN клиента: $CLIENT_NAME"

# Проверка существования директории
if [ ! -d "$EASY_RSA_DIR" ]; then
    echo "[!] Ошибка: Директория $EASY_RSA_DIR не найдена"
    exit 1
fi

cd "$EASY_RSA_DIR"

# Проверка, не существует ли уже клиент
if [ -f "pki/issued/${CLIENT_NAME}.crt" ]; then
    echo "[!] Клиент $CLIENT_NAME уже существует!"
    read -p "Пересоздать? (yes/no): " RECREATE
    if [ "$RECREATE" != "yes" ]; then
        echo "[*] Отменено"
        exit 0
    fi
    echo "[*] Удаление старого клиента..."
    ./easyrsa revoke "$CLIENT_NAME" || true
fi

# Создание запроса на сертификат
echo "[*] Создание запроса на сертификат..."
./easyrsa gen-req "$CLIENT_NAME" nopass <<EOF

EOF

# Подписание сертификата
echo "[*] Подписание сертификата..."
./easyrsa sign-req client "$CLIENT_NAME" <<EOF
yes
EOF

# Создание директории для клиентских файлов
mkdir -p "$CLIENT_DIR"

# Создание .ovpn файла
echo "[*] Создание конфигурационного файла ${CLIENT_NAME}.ovpn..."

cat > "${CLIENT_DIR}/${CLIENT_NAME}.ovpn" <<EOF
# OpenVPN Client Configuration
# Клиент: $CLIENT_NAME
# Создан: $(date)

client
dev tun
proto udp
remote $SERVER_IP 1194
resolv-retry infinite
nobind
persist-key
persist-tun
cipher AES-256-GCM
auth SHA256
compress lz4-v2
verb 3

# Сертификаты встроены ниже
<ca>
EOF

# Добавление CA сертификата
cat "${EASY_RSA_DIR}/pki/ca.crt" >> "${CLIENT_DIR}/${CLIENT_NAME}.ovpn"

cat >> "${CLIENT_DIR}/${CLIENT_NAME}.ovpn" <<EOF
</ca>

<cert>
EOF

# Добавление клиентского сертификата
openssl x509 -in "${EASY_RSA_DIR}/pki/issued/${CLIENT_NAME}.crt" >> "${CLIENT_DIR}/${CLIENT_NAME}.ovpn"

cat >> "${CLIENT_DIR}/${CLIENT_NAME}.ovpn" <<EOF
</cert>

<key>
EOF

# Добавление приватного ключа
cat "${EASY_RSA_DIR}/pki/private/${CLIENT_NAME}.key" >> "${CLIENT_DIR}/${CLIENT_NAME}.ovpn"

cat >> "${CLIENT_DIR}/${CLIENT_NAME}.ovpn" <<EOF
</key>
EOF

echo ""
echo "[+] Клиент $CLIENT_NAME успешно создан!"
echo ""
echo "Файл конфигурации: ${CLIENT_DIR}/${CLIENT_NAME}.ovpn"
echo "Размер файла: $(du -h "${CLIENT_DIR}/${CLIENT_NAME}.ovpn" | cut -f1)"
echo ""
echo "Для скачивания на Windows выполните:"
echo "scp -i \"путь_к_ключу\" ali@${SERVER_IP}:~/openvpn-clients/${CLIENT_NAME}.ovpn C:\\Users\\user\\Desktop\\"
echo ""
