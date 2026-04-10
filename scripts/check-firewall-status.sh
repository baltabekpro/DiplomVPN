#!/bin/bash
# check-firewall-status.sh
# Проверка статуса и здоровья firewall

YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║        ПРОВЕРКА СТАТУСА FIREWALL                   ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
echo ""

# 1. Проверка политик
echo -e "${YELLOW}[*] Политики по умолчанию:${NC}"
POLICIES=$(iptables -L -n | grep "^Chain")
if echo "$POLICIES" | grep -q "INPUT (policy DROP)"; then
    echo -e "${GREEN}✓ INPUT: DROP${NC}"
else
    echo -e "${RED}✗ INPUT: не DROP${NC}"
fi

if echo "$POLICIES" | grep -q "FORWARD (policy DROP)"; then
    echo -e "${GREEN}✓ FORWARD: DROP${NC}"
else
    echo -e "${RED}✗ FORWARD: не DROP${NC}"
fi

if echo "$POLICIES" | grep -q "OUTPUT (policy ACCEPT)"; then
    echo -e "${GREEN}✓ OUTPUT: ACCEPT${NC}"
else
    echo -e "${RED}✗ OUTPUT: не ACCEPT${NC}"
fi

# 2. IP Forwarding
echo -e "\n${YELLOW}[*] IP Forwarding:${NC}"
FORWARD=$(cat /proc/sys/net/ipv4/ip_forward 2>/dev/null)
if [ "$FORWARD" = "1" ]; then
    echo -e "${GREEN}✓ IP Forwarding: включен${NC}"
else
    echo -e "${RED}✗ IP Forwarding: отключен${NC}"
fi

# 3. Количество правил
echo -e "\n${YELLOW}[*] Количество правил:${NC}"
INPUT_COUNT=$(iptables -L INPUT -n | tail -n +3 | wc -l)
FORWARD_COUNT=$(iptables -L FORWARD -n | tail -n +3 | wc -l)
OUTPUT_COUNT=$(iptables -L OUTPUT -n | tail -n +3 | wc -l)
NAT_COUNT=$(iptables -t nat -L -n | tail -n +3 | wc -l)

echo "INPUT: $INPUT_COUNT"
echo "FORWARD: $FORWARD_COUNT"
echo "OUTPUT: $OUTPUT_COUNT"
echo "NAT: $NAT_COUNT"
echo "TOTAL: $((INPUT_COUNT + FORWARD_COUNT + OUTPUT_COUNT + NAT_COUNT))"

# 4. Проверка сервисов
echo -e "\n${YELLOW}[*] Статус сервисов:${NC}"
if systemctl is-active --quiet ssh; then
    echo -e "${GREEN}✓ SSH: активен${NC}"
else
    echo -e "${RED}✗ SSH: неактивен${NC}"
fi

if systemctl is-active --quiet openvpn@server 2>/dev/null; then
    echo -e "${GREEN}✓ OpenVPN: активен${NC}"
else
    echo -e "${RED}✗ OpenVPN: неактивен или не нужен${NC}"
fi

# 5. Проверка портов
echo -e "\n${YELLOW}[*] Слушающие порты:${NC}"
LISTEN_COUNT=$(ss -tulpn 2>/dev/null | grep LISTEN | wc -l)
echo "Всего слушающих портов: $LISTEN_COUNT"
echo "SSH (22):"
ss -tulpn 2>/dev/null | grep :22 || echo "  не слушает"

# 6. Соединения
echo -e "\n${YELLOW}[*] Активные соединения:${NC}"
ESTABLISHED=$(ss -tun 2>/dev/null | grep ESTAB | wc -l)
LISTEN=$(ss -tun 2>/dev/null | grep LISTEN | wc -l)
CONNTRACK=$(cat /proc/net/nf_conntrack 2>/dev/null | wc -l)

echo "ESTABLISHED: $ESTABLISHED"
echo "LISTEN: $LISTEN"
echo "conntrack entries: $CONNTRACK / $(cat /proc/sys/net/netfilter/nf_conntrack_max 2>/dev/null || echo "unknown")"

# 7. Статус сохра­нённых правил
echo -e "\n${YELLOW}[*] Сохранённые конфигурации:${NC}"
if [ -f /etc/iptables/rules.v4 ]; then
    echo -e "${GREEN}✓ /etc/iptables/rules.v4 существует${NC}"
    SIZE=$(du -h /etc/iptables/rules.v4 | cut -f1)
    echo "  Размер: $SIZE"
else
    echo -e "${RED}✗ /etc/iptables/rules.v4 не найден${NC}"
fi

# 8. Логирование
echo -e "\n${YELLOW}[*] Логирование:${NC}"
LOG_ENTRIES=$(grep -c "DROP\|REJECT" /var/log/syslog 2>/dev/null || echo "0")
echo "DROP/REJECT логов за последний час: $LOG_ENTRIES"

# 9. Памяти и CPU
echo -e "\n${YELLOW}[*] Ресурсы системы:${NC}"
MEMORY=$(free -h | grep Mem | awk '{print "Памяти: " $2 " (используется " $3 ")"}')
UPTIME=$(uptime | awk -F'load average' '{print "Uptime: " $1}')

echo "$MEMORY"
echo "$UPTIME"
echo "CPU cores: $(nproc)"

# 10. Рекомендации
echo -e "\n${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║             РЕКОМЕНДАЦИИ                           ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"

# Проверкa IP Forwarding
if [ "$FORWARD" != "1" ]; then
    echo -e "${YELLOW}[!] IP Forwarding отключен. Включите:${NC}"
    echo "    sudo sysctl -w net.ipv4.ip_forward=1"
fi

# Проверка сохранённых правил
if [ ! -f /etc/iptables/rules.v4 ]; then
    echo -e "${YELLOW}[!] Правила не сохранены. Сохраните:${NC}"
    echo "    sudo iptables-save | sudo tee /etc/iptables/rules.v4"
fi

# Проверка очереди соединений
if [ "$CONNTRACK" -gt 0 ]; then
    MAX=$(cat /proc/sys/net/netfilter/nf_conntrack_max)
    PERCENT=$((CONNTRACK * 100 / MAX))
    if [ "$PERCENT" -gt 80 ]; then
        echo -e "${RED}[!] conntrack таблица более чем на 80% заполнена!${NC}"
        echo "    Увеличьте: sudo sysctl -w net.netfilter.nf_conntrack_max=524288"
    fi
fi

echo -e "\n${GREEN}[+] Проверка завершена!${NC}"
