#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p backups
TS=$(date +%F-%H%M%S)

echo "Делаем дамп базы данных..."
docker compose exec -T db sh -c \
  'exec mariadb-dump -uroot -p"$MARIADB_ROOT_PASSWORD" --single-transaction "$MARIADB_DATABASE"' \
  | gzip > "backups/glpi-db-$TS.sql.gz"

echo "Архивируем файлы GLPI..."
docker compose exec -T glpi tar -czf - -C /var/www/html glpi \
  > "backups/glpi-files-$TS.tar.gz"

echo "Готово:"
ls -lh backups/glpi-*$TS*
