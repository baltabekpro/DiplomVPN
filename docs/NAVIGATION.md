# Навигация по документации

Этот файл поможет быстро найти нужную информацию в проекте.

---

## 🚀 Начало работы

Если вы только начинаете работу с проектом:

1. [README.md](../README.md) - общее описание проекта
2. [SERVER_STATUS_REPORT.md](SERVER_STATUS_REPORT.md) - текущее состояние сервера
3. [architecture/ARCHITECTURE.md](architecture/ARCHITECTURE.md) - архитектура системы

---

## 👥 Для пользователей VPN

### Подключение к VPN
- [guides/CLIENT_CONNECTION_GUIDE.md](guides/CLIENT_CONNECTION_GUIDE.md) - **Полное руководство по подключению**
  - Инструкции для Windows, Linux, macOS, Android, iOS
  - Решение проблем
  - Проверка подключения

### Файлы конфигурации
- `configs/client/client1.ovpn` - тестовый клиент
- `configs/client/ivanov_a.ovpn` - для Иванова А.
- `configs/client/oralbayev_b.ovpn` - для Оралбаева Б.

---

## 🔧 Для администраторов

### Развертывание и настройка
- [guides/DEPLOYMENT_GUIDE.md](guides/DEPLOYMENT_GUIDE.md) - **Пошаговое развертывание системы**
- [guides/OPENVPN_SERVER_SETUP.md](guides/OPENVPN_SERVER_SETUP.md) - **Полное руководство по OpenVPN**
- [OPENVPN_QUICK_REFERENCE.md](OPENVPN_QUICK_REFERENCE.md) - Быстрая справка по командам

### Управление
- [guides/ADMIN_CLIENT_MANAGEMENT.md](guides/ADMIN_CLIENT_MANAGEMENT.md) - Управление клиентами VPN
- [SERVER_STATUS_REPORT.md](SERVER_STATUS_REPORT.md) - Отчет о состоянии сервера
- [TROUBLESHOOTING.md](TROUBLESHOOTING.md) - Решение проблем

### Архитектура и примеры
- [architecture/ARCHITECTURE.md](architecture/ARCHITECTURE.md) - Архитектура системы
- [examples/CONFIGURATION_EXAMPLES.md](examples/CONFIGURATION_EXAMPLES.md) - Примеры конфигураций
- [examples/EXAMPLE_CLIENT_CREATION.md](examples/EXAMPLE_CLIENT_CREATION.md) - Пример создания клиента

### Тестирование
- [TESTING.md](TESTING.md) - Тестирование системы

---

## 📊 Отчеты и итоги

- [FINAL_SUMMARY.md](FINAL_SUMMARY.md) - Итоговая сводка проекта
- [OPENVPN_SETUP_SUMMARY.md](OPENVPN_SETUP_SUMMARY.md) - Отчет о настройке OpenVPN
- [ROLLBACK_SUMMARY.md](ROLLBACK_SUMMARY.md) - Отчет об откате изменений
- [CLEANUP_SUMMARY.md](CLEANUP_SUMMARY.md) - Очистка и обслуживание

---

## 🛠️ Скрипты

### Firewall
- `scripts/firewall/firewall-basic-setup.sh` - Базовая настройка firewall
- `scripts/firewall/check-firewall-status.sh` - Проверка статуса
- `scripts/firewall/backup-firewall-config.sh` - Резервное копирование

### OpenVPN
- `scripts/openvpn/create-vpn-client.sh` - Создание VPN клиента
- `scripts/openvpn/create-multiple-clients.sh` - Создание нескольких клиентов

### PowerShell (Windows)
- `scripts/setup-rdp.ps1` - Настройка RDP
- `scripts/RDP_SETUP_COMMANDS.ps1` - Команды RDP
- `scripts/upload-to-github.ps1` - Загрузка на GitHub

---

## 📁 Структура проекта

```
DiplomVPN/
├── docs/                          # Документация
│   ├── architecture/              # Архитектура
│   ├── guides/                    # Руководства
│   ├── examples/                  # Примеры
│   └── [отчеты и справки]
├── scripts/                       # Скрипты
│   ├── firewall/                  # Firewall скрипты
│   └── openvpn/                   # OpenVPN скрипты
├── configs/                       # Конфигурации
│   └── client/                    # Клиентские .ovpn файлы
├── screenshots/                   # Скриншоты (34 файла)
└── backups/                       # Резервные копии
```

---

## 🔍 Быстрый поиск

### Нужно подключиться к VPN?
→ [guides/CLIENT_CONNECTION_GUIDE.md](guides/CLIENT_CONNECTION_GUIDE.md)

### Нужно настроить сервер?
→ [guides/OPENVPN_SERVER_SETUP.md](guides/OPENVPN_SERVER_SETUP.md)

### Нужно добавить пользователя?
→ [guides/ADMIN_CLIENT_MANAGEMENT.md](guides/ADMIN_CLIENT_MANAGEMENT.md)

### Проблемы с подключением?
→ [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

### Нужны команды?
→ [OPENVPN_QUICK_REFERENCE.md](OPENVPN_QUICK_REFERENCE.md)

---

**Последнее обновление:** 11 апреля 2026
