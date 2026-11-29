#!/usr/bin/env bash
# Bölüm 3'te oluşturulan container ve image'ları siler. Senin diğer container'larına dokunmaz.
docker rm -f app app2 app-r app-init uyku bellek >/dev/null 2>&1
docker rmi myapp:hata myapp:1.0 myapp:1.1 >/dev/null 2>&1
echo "Temizlendi."
