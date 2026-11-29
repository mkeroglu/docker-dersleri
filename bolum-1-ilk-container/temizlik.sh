#!/usr/bin/env bash
# Bölüm 1'de oluşturulan container'ları siler. Image'lara ve senin diğer container'larına dokunmaz.
docker rm -f web web2 web3 apache 2>/dev/null
# hello-world container'ları (isimleri rastgele) image'a göre bulunup silinir
ids=$(docker ps -aq --filter ancestor=hello-world)
[ -n "$ids" ] && docker rm $ids >/dev/null
echo "Temizlendi. Kalan container'lar:"
docker ps -a
