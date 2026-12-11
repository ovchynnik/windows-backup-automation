# Windows Backup Automation

Історичні CMD-скрипти оновлено: залишено BAT entrypoints, основну логіку перенесено до PowerShell. PostgreSQL dump + перевірка структури архіву, окрема синхронізація з S3.

## Вимоги

Windows PowerShell 5.1+, PostgreSQL client tools (`pg_dump`, `pg_restore` у PATH; версія сумісна з сервером), AWS CLI для синхронізації.

## Налаштування

Задайте локально `PGHOST`, `PGDATABASE`, `PGUSER`, `PGPASSFILE`, `BACKUP_DIR`; за потреби `PGPORT`, `PGSSLMODE`. Паролі зберігайте у приватному pgpass-файлі з обмеженими ACL. Для S3 задайте `BACKUP_S3_URI` та використовуйте авторизований AWS profile/role.

```powershell
cd 1C-backup
.\backup_postgres_1c.bat
.\sync.ps1 -WhatIf
.\aws_sync_1c.bat
```

У разі помилки dump не публікується під фінальним іменем; `pg_restore --list` не замінює повний тест відновлення. S3 sync не видаляє локальні копії. Налаштуйте retention окремо після перевірки відновлення. Старий автоматичний `.dt` export 1C з паролями в аргументах та блокуванням користувачів вилучено. Виконуйте його підтримуваним адміністративним інструментом у погоджене вікно і додавайте перевірений `.dt` до `BACKUP_DIR` перед sync. Це навмисне обмеження функціональності.

## Перевірки

Перед застосуванням перевіряйте конфігурацію у власному тестовому середовищі. Див. `SECURITY.md`. GitHub Actions ще не налаштовано.

## CI and license

GitHub Actions runs static checks and available local tests on push and pull requests. No live deployment or credentials are required. See `LICENSE` for license terms.
