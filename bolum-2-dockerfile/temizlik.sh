#!/usr/bin/env bash
# Bölüm 2'de oluşturulan container ve image'ları siler. Senin diğer image'larına dokunmaz.
docker rm -f app 2>/dev/null
docker rmi myapp:bad myapp:1.0 myapp:yanlis 2>/dev/null
echo "Temizlendi. Kalan myapp image'ları:"
docker images myapp
