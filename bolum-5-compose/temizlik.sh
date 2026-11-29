#!/usr/bin/env bash
# Bölüm 5'te oluşturulanları siler: compose projesi, 'web' ve 'redis' adlı container'lar, sayac-ag ağı, redis-veri volume'u, image'lar.
cd "$(dirname "$0")"
docker compose -f compose-saglik.yaml down -v >/dev/null 2>&1
docker compose down -v >/dev/null 2>&1
docker rm -f web redis >/dev/null 2>&1
docker network rm sayac-ag >/dev/null 2>&1
docker volume rm redis-veri >/dev/null 2>&1
docker rmi sayac-web bolum-5-compose-web >/dev/null 2>&1
echo "Temizlendi."
