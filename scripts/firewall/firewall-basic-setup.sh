#!/bin/bash
# firewall-basic-setup.sh
# Базовая конфигурация firewall с основным фильтром пакетов

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}╔════════════════════════════════════════╗${NC}"
echo -e "${YELLOW}║   Базовая конфигурация Firewall        ║${NC}"
echo -e "${YELLOW}╚════════════════════════════════════════╝${NC}"

# Проверка прав администратора
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}[!] Этот скрипт должен быть запущен от root!${NC}"
   exit 1
fi

# Переменные
EXTERNAL_INT="eth0"
INTERNAL_NETWORK="10.128.0.0/24"

# Шаг 1: Установка политик по умолчанию
echo -e "${YELLOW}[*] Шаг 1: Установка политик по умолчанию${NC}"
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT
echo -e "${GREEN}[+] Политики установлены${NC}"

# Шаг 2: Loopback интерфейс
echo -e "${YELLOW}[*] Шаг 2: Разрешение loopback${NC}"
iptables -A INPUT -i lo -j ACCEPT
iptables -A OUTPUT -o lo -j ACCEPT
echo -e "${GREEN}[+] Loopback разрешен${NC}"

# Шаг 3: Established соединения
echo -e "${YELLOW}[*] Шаг 3: Разрешение ESTABLISHED/RELATED соединений${NC}"
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
echo -e "${GREEN}[+] ESTABLISHED/RELATED разрешены${NC}"

# Шаг 4: Защита от сканирования
echo -e "${YELLOW}[*] Шаг 4: Добавление защиты от сканирования портов${NC}"
iptables -A INPUT -f -j DROP  # Блокировать фрагментированные пакеты
iptables -A INPUT -m state --state INVALID -j DROP  # Invalid пакеты
iptables -A INPUT -p tcp --tcp-flags ALL ALL -j DROP  # XMAS scan
iptables -A INPUT -p tcp --tcp-flags ALL NONE -j DROP  # NULL scan
echo -e "${GREEN}[+] Защита от сканирования добавлена${NC}"

# Шаг 5: Rate limiting для ICMP
echo -e "${YELLOW}[*] Шаг 5: Добавление rate limiting для ICMP${NC}"
iptables -A INPUT -p icmp -m limit --limit 1/s --limit-burst 1 -j ACCEPT
iptables -A INPUT -p icmp -j DROP
echo -e "${GREEN}[+] ICMP rate limiting добавлен${NC}"

# Шаг 6: SSH доступ
echo -e "${YELLOW}[*] Шаг 6: Разрешение SSH (порт 22)${NC}"
iptables -A INPUT -p tcp --dport 22 -j ACCEPT
echo -e "${GREEN}[+] SSH разрешен${NC}"

# Шаг 7: IP Forwarding
echo -e "${YELLOW}[*] Шаг 7: Включение IP Forwarding${NC}"
sysctl -w net.ipv4.ip_forward=1 > /dev/null
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
sysctl -p > /dev/null
echo -e "${GREEN}[+] IP Forwarding включен${NC}"

# Шаг 8: FORWARD для локальной сети
echo -e "${YELLOW}[*] Шаг 8: Добавление FORWARD правил${NC}"
iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -s ${INTERNAL_NETWORK} -j ACCEPT
echo -e "${GREEN}[+] FORWARD правила добавлены${NC}"

# Шаг 9: NAT (Masquerading)
echo -e "${YELLOW}[*] Шаг 9: Конфигурация NAT${NC}"
iptables -t nat -A POSTROUTING -o ${EXTERNAL_INT} -j MASQUERADE
echo -e "${GREEN}[+] NAT включен${NC}"

# Шаг 10: Сохранение
echo -e "${YELLOW}[*] Шаг 10: Сохранение конфигурации${NC}"
mkdir -p /etc/iptables
iptables-save > /etc/iptables/rules.v4
echo -e "${GREEN}[+] Конфигурация сохранена в /etc/iptables/rules.v4${NC}"

# Вывести статистику
echo -e "\n${YELLOW}═══════════════════════════════════════${NC}"
echo -e "${GREEN}[+] Конфигурация успешно завершена!${NC}"
echo -e "${YELLOW}═══════════════════════════════════════${NC}"

echo -e "${YELLOW}[*] Текущие правила:${NC}"
iptables -L -v -n | head -20

echo -e "\n${YELLOW}[*] Статистика:${NC}"
echo "Правил в INPUT: $(iptables -L INPUT -n | tail -n +3 | wc -l)"
echo "Правил в FORWARD: $(iptables -L FORWARD -n | tail -n +3 | wc -l)"
echo "Правил в OUTPUT: $(iptables -L OUTPUT -n | tail -n +3 | wc -l)"
echo "Правил в NAT: $(iptables -t nat -L -n | tail -n +3 | wc -l)"

echo -e "\n${GREEN}[+] Firewall готов к использованию!${NC}"
