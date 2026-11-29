#!/usr/bin/env bash
# Bölüm 6'da oluşturulan container ve image'ları siler (registry, sunucu-a, sunucu-b, myapp).
docker rm -f registry sunucu-a sunucu-b >/dev/null 2>&1
docker rmi localhost:5001/myapp:1.0 localhost:5001/myapp:1.1 localhost:5001/myapp:latest myapp:1.0 >/dev/null 2>&1
echo "Temizlendi."
