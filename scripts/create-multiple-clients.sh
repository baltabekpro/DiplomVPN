#!/bin/bash

# Скрипт для массового создания VPN клиентов
# Использование: ./create-multiple-clients.sh список_клиентов.txt

set -e

if [ -z "$1" ]; then
    echo "Использование: $0 файл_со_списком_клиентов"
    echo ""
    echo "Формат файла (один клиент на строку):"
    echo "ivanov"
    echo "petrov"
    echo "sidorov"
    echo ""
    exit 1
fi

CLIENT_LIST="$1"

if [ ! -f "$CLIENT_LIST" ]; then
    echo "[!] Ошибка: Файл $CLIENT_LIST не найден"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CREATE_SCRIPT="${SCRIPT_DIR}/create-vpn-client.sh"

if [ ! -f "$CREATE_SCRIPT" ]; then
    echo "[!] Ошибка: Скрипт $CREATE_SCRIPT не найден"
    exit 1
fi

chmod +x "$CREATE_SCRIPT"

echo "[*] Начало массового создания клиентов..."
echo ""

SUCCESS_COUNT=0
FAIL_COUNT=0

while IFS= read -r client_name; do
    # Пропуск пустых строк и комментариев
    if [ -z "$client_name" ] || [[ "$client_name" =~ ^# ]]; then
        continue
    fi
    
    echo "========================================="
    echo "Создание клиента: $client_name"
    echo "========================================="
    
    if "$CREATE_SCRIPT" "$client_name"; then
        ((SUCCESS_COUNT++))
    else
        echo "[!] Ошибка при создании клиента $client_name"
        ((FAIL_COUNT++))
    fi
    
    echo ""
done < "$CLIENT_LIST"

echo "========================================="
echo "Завершено!"
echo "========================================="
echo "Успешно создано: $SUCCESS_COUNT"
echo "Ошибок: $FAIL_COUNT"
echo ""
echo "Все файлы находятся в: ~/openvpn-clients/"
ls -lh ~/openvpn-clients/*.ovpn 2>/dev/null || echo "Нет созданных файлов"
