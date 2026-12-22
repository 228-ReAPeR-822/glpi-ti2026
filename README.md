# GLPI Helpdesk (Docker)

Автор: Лялькин Геннадий

Self-hosted helpdesk для интернет-провайдера: GLPI 11 + MariaDB 11.4 + Nginx (TLS) + Mailpit.

## Состав стека

- `glpi/glpi:11.0` — веб-приложение GLPI
- `mariadb:11.4` — база данных
- `nginxinc/nginx-unprivileged:1.27-alpine` — reverse proxy, TLS, заголовки безопасности, rate limiting
- `alpine:3.20` — генерация самоподписанного сертификата (`certgen`)
- `axllent/mailpit:v1.35.1` — локальный SMTP-перехватчик писем

## Установка

1. Подготовить окружение:
```bash
cp .env.example .env
chmod 600 .env
# отредактировать пароли и DOMAIN в .env
```

2. Добавить домен в `/etc/hosts`:
```bash
echo "127.0.0.1 glpi.helpdesk.local" | sudo tee -a /etc/hosts
```

3. Запустить стек:
```bash
docker compose up -d
docker compose logs -f glpi
```

При первом запуске GLPI выполнит автоустановку (может занять 1–2 минуты).

## Доступ

- Приложение: `https://glpi.helpdesk.local/`
- Первый вход: `glpi` / `glpi` (сразу сменить пароль)
- Почта (Mailpit): `http://127.0.0.1:8025/`

## Бэкап и восстановление

```bash
./scripts/backup.sh
./scripts/restore.sh
```

Дампы БД и архивы файлов сохраняются в `backups/` (исключён из Git).

## Безопасность

- Наружу открыты только 80/443 (Nginx); БД и приложение доступны только во внутренней сети `glpi_net`.
- TLS, HTTP→HTTPS, HSTS, CSP, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`.
- Rate limiting на вход (`5r/m`) и общий лимит (`30r/s`).
- Встроенная 2FA (TOTP) для учётных записей GLPI.
- Секреты хранятся в `.env` (chmod 600), в Git не коммитятся.
