# Система межсетевого экранирования (Firewall + VPN)

Дипломный проект по настройке и развертыванию системы межсетевого экранирования на базе Ubuntu 24.04 LTS с использованием iptables и OpenVPN.

## 📋 Описание проекта

Проект представляет собой полноценную систему защиты локальной сети с функциями:
- Фильтрация пакетов (packet filtering)
- Stateful inspection (отслеживание состояния соединений)
- NAT и port forwarding
- VPN сервер (OpenVPN)
- Защита от DDoS и сканирования портов
- Мониторинг и логирование

## 🗂️ Структура проекта

```
.
├── docs/                                    # Документация
│   ├── architecture/                        # Архитектурные документы
│   │   └── ARCHITECTURE.md                  # Диаграммы и описание архитектуры
│   ├── guides/                              # Руководства
│   │   ├── DEPLOYMENT_GUIDE.md              # Пошаговое руководство по развертыванию
│   │   ├── VERIFIED_DEPLOYMENT.md           # Проверенное развертывание
│   │   ├── INSTALLATION.md                  # Установка компонентов
│   │   ├── ADMIN_CLIENT_MANAGEMENT.md       # Управление клиентами
│   │   ├── CLIENT_SETUP_SUMMARY.md          # Настройка клиентов
│   │   ├── QUICKSTART_CLIENT_SETUP.md       # Быстрая настройка клиентов
│   │   ├── VPN_WINDOWS_CLIENT_SETUP.md      # Настройка VPN на Windows
│   │   ├── WINDOWS_RDP_SETUP.md             # Настройка RDP на Windows
│   │   ├── XRDP_SETUP_GUIDE.md              # Настройка XRDP
│   │   └── QUICK_RDP_GUIDE.md               # Быстрое руководство по RDP
│   ├── examples/                            # Примеры конфигураций
│   │   ├── CONFIGURATION_EXAMPLES.md        # Примеры конфигураций
│   │   └── EXAMPLE_CLIENT_CREATION.md       # Пример создания клиента
│   ├── INDEX.md                             # Индекс документации
│   ├── PLAN.md                              # План проекта
│   ├── PROJECT_STRUCTURE.md                 # Структура проекта
│   ├── QUICKREF.md                          # Быстрая справка
│   ├── TESTING.md                           # Тестирование
│   ├── TROUBLESHOOTING.md                   # Решение проблем
│   ├── FINAL_SUMMARY.md                     # Итоговая сводка
│   ├── CLEANUP_SUMMARY.md                   # Очистка и обслуживание
│   └── SUMMARY.txt                          # Краткая сводка
├── scripts/                                 # Скрипты автоматизации
│   ├── firewall/                            # Скрипты firewall
│   │   ├── firewall-basic-setup.sh          # Базовая настройка firewall
│   │   ├── check-firewall-status.sh         # Проверка статуса firewall
│   │   └── backup-firewall-config.sh        # Резервное копирование конфигурации
│   ├── openvpn/                             # Скрипты OpenVPN
│   │   ├── create-vpn-client.sh             # Создание VPN клиента
│   │   └── create-multiple-clients.sh       # Создание нескольких клиентов
│   ├── setup-rdp.ps1                        # Настройка RDP (PowerShell)
│   ├── RDP_SETUP_COMMANDS.ps1               # Команды настройки RDP
│   └── upload-to-github.ps1                 # Загрузка на GitHub
├── configs/                                 # Конфигурационные файлы
│   └── client/                              # Клиентские конфигурации VPN
│       ├── client1.ovpn                     # Пример клиентской конфигурации
│       ├── ivanov_a.ovpn                    # Конфигурация для Иванова
│       └── oralbayev_b.ovpn                 # Конфигурация для Оралбаева
├── screenshots/                             # Скриншоты для документации (34 файла)
└── backups/                                 # Резервные копии конфигураций
```

## 🚀 Быстрый старт

### Подключение к VPN

1. Получите персональный файл `.ovpn` из папки [configs/client/](configs/client/)
   - `client1.ovpn` - тестовый клиент
   - `ivanov_a.ovpn` - для Иванова А.
   - `oralbayev_b.ovpn` - для Оралбаева Б.

2. Установите OpenVPN клиент:
   - **Windows:** [OpenVPN GUI](https://openvpn.net/community-downloads/)
   - **macOS:** [Tunnelblick](https://tunnelblick.net/)
   - **Linux:** `sudo apt install openvpn`

3. Импортируйте конфигурацию и подключитесь

Подробная инструкция: [Руководство по подключению](docs/guides/CLIENT_CONNECTION_GUIDE.md)

## 🛠️ Технологии

- **ОС:** Ubuntu 24.04 LTS
- **Firewall:** iptables/nftables
- **VPN:** OpenVPN
- **Шифрование:** AES-256-GCM
- **Аутентификация:** PKI (сертификаты)

## 📊 Параметры системы

- **Внешний IP:** 94.131.92.101
- **Внутренний IP:** 10.128.0.19
- **VPN подсеть:** 10.8.0.0/24
- **OpenVPN порт:** 1194/UDP

## 📖 Документация

Для удобной навигации по документации см. [docs/NAVIGATION.md](docs/NAVIGATION.md)

### Для пользователей VPN:
- [Руководство по подключению](docs/guides/CLIENT_CONNECTION_GUIDE.md) - как подключиться к VPN

### Для администраторов:
- [Архитектура системы](docs/architecture/ARCHITECTURE.md) - детальное описание компонентов
- [Руководство по развертыванию](docs/guides/DEPLOYMENT_GUIDE.md) - пошаговая инструкция
- [Настройка OpenVPN сервера](docs/guides/OPENVPN_SERVER_SETUP.md) - полное руководство по OpenVPN
- [Краткая справка OpenVPN](docs/OPENVPN_QUICK_REFERENCE.md) - быстрые команды
- [Отчет о состоянии сервера](docs/SERVER_STATUS_REPORT.md) - текущий статус системы
- [Управление клиентами](docs/guides/ADMIN_CLIENT_MANAGEMENT.md) - добавление/удаление VPN клиентов
- [Примеры конфигураций](docs/examples/CONFIGURATION_EXAMPLES.md) - готовые примеры
- [Решение проблем](docs/TROUBLESHOOTING.md) - устранение неполадок

## 🔒 Безопасность

- Политика DROP по умолчанию
- Защита от port scanning
- Rate limiting для ICMP
- Connection tracking (conntrack)
- VPN с сертификатной аутентификацией
- Шифрование AES-256-GCM

## 📝 Лицензия

Дипломный проект для образовательных целей.
