#!/bin/sh
set -eu

if [ "$#" -lt 1 ]; then
    echo "Pemakaian: ./rollback.sh <commit-sha-tag>"
    exit 1
fi

TAG="$1"
if [ "$TAG" = "latest" ]; then
    echo "Error: tag 'latest' dilarang untuk produksi/rollback."
    exit 1
fi

if [ ! -f .env ]; then
    echo "Error: file .env tidak ditemukan di $(pwd)."
    exit 1
fi

set -a
. ./.env
set +a

if [ -z "${DOCKERHUB_IMAGE:-}" ]; then
    echo "Error: DOCKERHUB_IMAGE belum diset di .env (misal: username/arsip-digital-fe)."
    exit 1
fi

export IMAGE="docker.io/${DOCKERHUB_IMAGE}:${TAG}"
echo "Melakukan rollback ke $IMAGE ..."
docker compose pull arsip-digital-fe
docker compose up -d --no-build --remove-orphans

for i in $(seq 1 30); do
    if curl -fsS "http://127.0.0.1:${APP_PORT:-8004}/health/" > /dev/null; then
        echo "Rollback berhasil dan layanan sehat ($IMAGE)."
        exit 0
    fi
    sleep 2
done

echo "Rollback gagal: health check tidak merespons."
docker compose logs --tail 50 arsip-digital-fe
exit 1
