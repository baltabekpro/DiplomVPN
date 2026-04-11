# Навигация по документации

Этот файл поможет быстро найти нужную информацию в проекте.

## 🚀 Начало работы

Если вы только начинаете работу с проектом:

1. [README.md](../README.md) - общее описание проекта
2. [SERVER_STATUS_REPORT.md](SERVER_STATUS_REPORT.md) - текущее состояние сервера
3. [PLAN.md](PLAN.md) - план проекта
4. [architecture/ARCHITECTURE.md](architecture/ARCHITECTURE.md) - архитектура системы
5. [guides/DEPLOYMENT_GUIDE.md](guides/DEPLOYMENT_GUIDE.md) - пошаговое развертывание

## 📚 Руководства по установке и настройке

### Серверная часть
- [guides/INSTALLATION.md](guides/INSTALLATION.md) - установка компонентов
- [guides/VERIFIED_DEPLOYMENT.md](guides/VERIFIED_DEPLOYMENT.md) - проверенное развертывание
- [guides/DEPLOYMENT_GUIDE.md](guides/DEPLOYMENT_GUIDE.md) - полное руководство по развертыванию
- [guides/OPENVPN_SERVER_SETUP.md](guides/OPENVPN_SERVER_SETUP.md) - настройка OpenVPN сервера
- [OPENVPN_QUICK_REFERENCE.md](OPENVPN_QUICK_REFERENCE.md) - краткая справка по OpenVPN

### Клиентская часть
- [guides/QUICKSTART_CLIENT_SETUP.md](guides/QUICKSTART_CLIENT_SETUP.md) - быстрая настройка
- [guides/CLIENT_SETUP_SUMMARY.md](guides/CLIENT_SETUP_SUMMARY.md) - сводка по настройке клиентов
- [guides/VPN_WINDOWS_CLIENT_SETUP.md](guides/VPN_WINDOWS_CLIENT_SETUP.md) - VPN на Windows

### Удаленный доступ (RDP)
- [guides/QUICK_RDP_GUIDE.md](guides/QUICK_RDP_GUIDE.md) - быстрое руководство
- [guides/WINDOWS_RDP_SETUP.md](guides/WINDOWS_RDP_SETUP.md) - настройка RDP на Windows
- [guides/XRDP_SETUP_GUIDE.md](guides/XRDP_SETUP_GUIDE.md) - настройка XRDP

## 🔧 Администрирование

- [guides/ADMIN_CLIENT_MANAGEMENT.md](guides/ADMIN_CLIENT_MANAGEMENT.md) - управление клиентами
- [TROUBLESHOOTING.md](TROUBLESHOOTING.md) - решение проблем
- [TESTING.md](TESTING.md) - тестирование системы

## 📖 Примеры и справочники

- [examples/CONFIGURATION_EXAMPLES.md](examples/CONFIGURATION_EXAMPLES.md) - примеры конфигураций
- [examples/EXAMPLE_CLIENT_CREATION.md](examples/EXAMPLE_CLIENT_CREATION.md) - создание клиента
- [QUICKREF.md](QUICKREF.md) - быстрая справка по командам

## 📊 Итоги и структура

- [SERVER_STATUS_REPORT.md](SERVER_STATUS_REPORT.md) - отчет о состоянии сервера
- [FINAL_SUMMARY.md](FINAL_SUMMARY.md) - итоговая сводка проекта
- [CLEANUP_SUMMARY.md](CLEANUP_SUMMARY.md) - очистка и обслуживание
- [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md) - структура проекта
- [SUMMARY.txt](SUMMARY.txt) - краткая сводка
- [INDEX.md](INDEX.md) - индекс документации

## 🛠️ Скрипты

### Firewall
- `scripts/firewall/firewall-basic-setup.sh` - базовая настройка
- `scripts/firewall/check-firewall-status.sh` - проверка статуса
- `scripts/firewall/backup-firewall-config.sh` - резервное копирование

### OpenVPN
- `scripts/openvpn/create-vpn-client.sh` - создание одного клиента
- `scripts/openvpn/create-multiple-clients.sh` - создание нескольких клиентов

### PowerShell (Windows)
- `scripts/setup-rdp.ps1` - настройка RDP
- `scripts/RDP_SETUP_COMMANDS.ps1` - команды RDP
- `scripts/upload-to-github.ps1` - загрузка на GitHub

## 📁 Конфигурации

Клиентские конфигурации VPN находятся в `configs/client/`:
- `client1.ovpn` - пример конфигурации
- `ivanov_a.ovpn` - конфигурация для Иванова
- `oralbayev_b.ovpn` - конфигурация для Оралбаева

## 📸 Скриншоты

Все скриншоты для документации находятся в папке `screenshots/` (34 файла)

## 💾 Резервные копии

Резервные копии конфигураций сохраняются в папке `backups/`
