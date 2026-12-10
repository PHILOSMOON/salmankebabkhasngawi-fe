#!/bin/sh
set -e

echo "Menunggu database PostgreSQL..."
python - <<'PY'
import os
import sys
import time
import psycopg

for attempt in range(1, 31):
    try:
        with psycopg.connect(
            dbname=os.environ.get("DB_NAME", "arsip_fe"),
            user=os.environ.get("DB_USER", "postgres"),
            password=os.environ.get("DB_PASSWORD", ""),
            host=os.environ.get("DB_HOST", "db"),
            port=os.environ.get("DB_PORT", "5432"),
            connect_timeout=3,
        ):
            print("Database siap.")
            sys.exit(0)
    except Exception as exc:
        print(f"Menunggu database ({attempt}/30): {type(exc).__name__}")
        time.sleep(2)

print("Gagal terhubung ke database setelah 30 percobaan.", file=sys.stderr)
sys.exit(1)
PY

echo "Menjalankan migrasi database..."
python manage.py migrate --noinput

echo "Menjalankan Arsip Digital Frontend di port 8004..."
exec gunicorn config.wsgi:application \
    --bind 0.0.0.0:8004 \
    --workers "${GUNICORN_WORKERS:-2}" \
    --timeout 60 \
    --access-logfile - \
    --error-logfile -
