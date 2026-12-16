#!/usr/bin/env bash
# Dumps the FORGE database (pg_dump custom format) and deletes dumps older than N days.
#
#   DATABASE_URL=postgres://forge:...@host:5432/forge scripts/backup.sh [backup-dir] [keep-days]
#
# Defaults: ./backups and 14 days (BACKUP_DIR / KEEP_DAYS also work).
# Use it from a VPS cron job or a Coolify scheduled task. Needs pg_dump (postgresql-client).
# Restore: pg_restore --clean --if-exists --no-owner -d "$DATABASE_URL" backups/forge-YYYYmmdd-HHMMSS.dump
set -euo pipefail

: "${DATABASE_URL:?set DATABASE_URL}"
dir="${1:-${BACKUP_DIR:-./backups}}"
keep="${2:-${KEEP_DAYS:-14}}"

mkdir -p "$dir"
file="$dir/forge-$(date -u +%Y%m%d-%H%M%S).dump"
umask 077
trap 'rm -f "$file.partial"' ERR
pg_dump --format=custom --no-owner --dbname="$DATABASE_URL" --file="$file.partial"
mv "$file.partial" "$file"
find "$dir" -maxdepth 1 -name 'forge-*.dump' -type f -mtime "+$keep" -delete
echo "backup written: $file ($(du -h "$file" | cut -f1)); kept the last $keep days"
