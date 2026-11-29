#!/usr/bin/env bash
# Sıfırdan Docker · Bölüm 6 — videodaki komutları sırayla çalıştırır.
# Kullanım:  ./demo.sh            (adım adım, her adımda Enter)
#            ./demo.sh --hepsi    (beklemeden hepsi)
# Not: 5001, 5011 ve 5012 portlarını kullanır.

cd "$(dirname "$0")"
BEKLE=1; [ "$1" = "--hepsi" ] && BEKLE=0
R=localhost:5001

adim() {
  local aciklama="$1"; shift
  echo
  echo -e "\033[1;33m# $aciklama\033[0m"
  echo -e "\033[1;32m\$ $*\033[0m"
  [ $BEKLE = 1 ] && read -rp "   (Enter: çalıştır) "
  bash -c "$*"
}

echo "=== Kendi registry'miz ==="
adim "1) Registry de bir container (5001 portunda)" 'docker run -d -p 5001:5000 --name registry registry:2'
adim "2) Sürümünü söyleyen uygulama" 'cat Dockerfile'
adim "3) Sürüm 1.0 build" 'docker build -q --build-arg SURUM=1.0 -t myapp:1.0 .'
adim "4) tag: ikinci isim (kopya değil)" 'docker tag myapp:1.0 localhost:5001/myapp:1.0'
adim "5) İki isim, aynı ID" 'docker images --format "table {{.Repository}}:{{.Tag}}\t{{.ID}}" | grep myapp'

echo; echo "=== Push ve pull ==="
adim "6) Push" 'docker push localhost:5001/myapp:1.0'
adim "7) Registry'de ne var?" 'curl -s localhost:5001/v2/_catalog; curl -s localhost:5001/v2/myapp/tags/list'
adim "8) Yerelden sil (başka sunucudaymışız gibi)" 'docker rmi localhost:5001/myapp:1.0 myapp:1.0'
adim "9) Registry'den çek" 'docker pull localhost:5001/myapp:1.0'

echo; echo "=== latest tuzağı ==="
adim "10) 1.0'a latest etiketi ver ve gönder" 'docker tag localhost:5001/myapp:1.0 localhost:5001/myapp:latest && docker push localhost:5001/myapp:latest'
adim "11) Sunucu A latest'i çalıştırıyor" 'docker run -d --name sunucu-a -p 5011:5000 localhost:5001/myapp:latest'
adim "12) Sunucu A: sürüm 1.0" 'sleep 2; curl -s localhost:5011'
adim "13) Ertesi gün: sürüm 1.1" 'docker build -q --build-arg SURUM=1.1 -t localhost:5001/myapp:1.1 .'
adim "14) latest'i 1.1'e taşı, ikisini de gönder" 'docker tag localhost:5001/myapp:1.1 localhost:5001/myapp:latest && docker push -q localhost:5001/myapp:1.1 && docker push -q localhost:5001/myapp:latest'
adim "15) Sunucu B aynı komutla latest'i çekip çalıştırıyor" 'docker pull -q localhost:5001/myapp:latest && docker run -d --name sunucu-b -p 5012:5000 localhost:5001/myapp:latest'
adim "16) Aynı etiket, iki farklı sürüm!" 'sleep 2; echo "sunucu A: $(curl -s localhost:5011)"; echo "sunucu B: $(curl -s localhost:5012)"'
adim "17) docker ps: sunucu A'nın etiketi elinden alındı" 'docker ps --format "table {{.Names}}\t{{.Image}}" --filter name=sunucu'

echo; echo "=== Digest ==="
adim "18) Registry'deki etiketler" 'curl -s localhost:5001/v2/myapp/tags/list'
adim "19) Digest'ler: latest ile 1.1 aynı parmak izi" 'docker images --digests --format "table {{.Repository}}:{{.Tag}}\t{{.Digest}}" | grep 5001'
DIGEST=$(docker inspect --format "{{index .RepoDigests 0}}" localhost:5001/myapp:1.1 2>/dev/null)
adim "20) Digest ile çalıştır: içerik asla değişmez" "docker run --rm $DIGEST env | grep SURUM"

echo
echo "Bitti! Temizlik için: ./temizlik.sh"
