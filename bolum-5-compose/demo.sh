#!/usr/bin/env bash
# Sıfırdan Docker · Bölüm 5 — videodaki komutları sırayla çalıştırır.
# Kullanım:  ./demo.sh            (adım adım, her adımda Enter)
#            ./demo.sh --hepsi    (beklemeden hepsi)

cd "$(dirname "$0")"
BEKLE=1; [ "$1" = "--hepsi" ] && BEKLE=0

adim() {
  local aciklama="$1"; shift
  echo
  echo -e "\033[1;33m# $aciklama\033[0m"
  echo -e "\033[1;32m\$ $*\033[0m"
  [ $BEKLE = 1 ] && read -rp "   (Enter: çalıştır) "
  bash -c "$*"
}

echo "=== Compose olmadan: 5 ayrı komut ==="
adim "1) Ağ" 'docker network create sayac-ag'
adim "2) Volume" 'docker volume create redis-veri'
adim "3) Redis" 'docker run -d --name redis --network sayac-ag -v redis-veri:/data redis:7-alpine redis-server --appendonly yes'
adim "4) Uygulamanın image'ı" 'docker build -q -t sayac-web .'
adim "5) Web" 'docker run -d --name web --init --network sayac-ag -p 5000:5000 -e REDIS_HOST=redis sayac-web'
adim "6) Dene" 'sleep 2; curl -s localhost:5000'
adim "7) Elle kurduklarımızı temizle" 'docker rm -f web redis >/dev/null && docker network rm sayac-ag >/dev/null && docker volume rm redis-veri >/dev/null && echo temizlendi'

echo; echo "=== Compose ile: tek dosya, tek komut ==="
adim "8) compose.yaml" 'cat compose.yaml'
adim "9) Hepsini ayağa kaldır" 'docker compose up -d --build'
adim "10) Durum (redis dışarıya kapalı)" 'docker compose ps --format "table {{.Service}}\t{{.Status}}\t{{.Ports}}"'
adim "11) Üç istek (tarayıcıda da açabilirsin: http://localhost:5000)" 'sleep 2; curl -s localhost:5000; curl -s localhost:5000; curl -s localhost:5000'
adim "12) Loglar" 'docker compose logs web | tail -3'
adim "13) Compose'un kurduğu ağ ve volume" 'docker network ls --filter name=bolum-5; docker volume ls --filter name=bolum-5'

echo; echo "=== down ile down -v ==="
adim "14) down (init: true sayesinde hızlı)" 'time docker compose down'
adim "15) Tekrar başlat: sayaç kaldığı yerden" 'docker compose up -d 2>&1 | tail -2; sleep 2; curl -s localhost:5000'
adim "16) down -v: volume da silinir" 'docker compose down -v'
adim "17) Tekrar başlat: sayaç 1'e döndü" 'docker compose up -d 2>&1 | tail -2; sleep 2; curl -s localhost:5000'
adim "18) Kapat (volume kalsın)" 'docker compose down'

echo; echo "=== depends_on ve healthcheck ==="
adim "19) Healthcheck'li compose dosyası" 'cat compose-saglik.yaml'
adim "20) Başlat: Waiting → Healthy → web" 'docker compose -f compose-saglik.yaml up -d'
adim "21) Durum: redis (healthy)" 'docker compose -f compose-saglik.yaml ps --format "table {{.Service}}\t{{.Status}}"'
adim "22) Sayaç (volume duruyordu)" 'curl -s localhost:5000'

echo
echo "Bitti! Temizlik için: ./temizlik.sh"
