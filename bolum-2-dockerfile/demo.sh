#!/usr/bin/env bash
# Sıfırdan Docker · Bölüm 2 — videodaki komutları sırayla çalıştırır.
# Kullanım:  ./demo.sh            (adım adım, her adımda Enter)
#            ./demo.sh --hepsi    (beklemeden hepsi)
# Not: cache testi app.py'ye satır ekler; demo sonunda app.py eski haline döner.

cd "$(dirname "$0")"
BEKLE=1; [ "$1" = "--hepsi" ] && BEKLE=0
cp app.py /tmp/app.py.yedek.$$
trap 'cp /tmp/app.py.yedek.$$ app.py; rm -f /tmp/app.py.yedek.$$' EXIT

adim() {
  local aciklama="$1"; shift
  echo
  echo -e "\033[1;33m# $aciklama\033[0m"
  echo -e "\033[1;32m\$ $*\033[0m"
  [ $BEKLE = 1 ] && read -rp "   (Enter: çalıştır) "
  bash -c "$*"
}

adim "1) Uygulamamız" 'cat app.py'
adim "2) Tek bağımlılık" 'cat requirements.txt'
adim "3) Kötü Dockerfile" 'cat Dockerfile.kotu'
adim "4) Kötü Dockerfile ile build (python:latest indirilir, biraz sürer)" \
  'docker build -f Dockerfile.kotu -t myapp:bad .'
adim "5) Boyut: 1.65 GB civarı" 'docker images myapp'
adim "6) latest tuzağı: hangi Python geldi?" 'docker run --rm myapp:bad python --version'
adim "7) WORKDIR yok: dosyalarımız image'ın kökünde" 'docker run --rm myapp:bad ls /'

adim "8) Doğru Dockerfile" 'cat Dockerfile'
adim "9) .dockerignore" 'cat .dockerignore'
adim "10) Doğru Dockerfile ile build" 'docker build -t myapp:1.0 .'
adim "11) Boyut karşılaştırması" 'docker images myapp'
adim "12) Çalıştır" 'docker run -d -p 5000:5000 --name app myapp:1.0'
adim "13) İstek at (tarayıcıda da açabilirsin: http://localhost:5000)" 'sleep 2; curl -s localhost:5000'

adim "14) Cache testi için yanlış sıralı Dockerfile" 'cat Dockerfile.yanlis'
adim "15) Yanlış Dockerfile'ın cache'ini hazırla (bir kez build)" 'docker build -q -f Dockerfile.yanlis -t myapp:yanlis .'
adim "16) Koda bir satır ekle" 'echo "# yeni satir" >> app.py'
adim "17) Yanlış sıra: pip install yeniden çalışır" 'time docker build -q -f Dockerfile.yanlis -t myapp:yanlis .'
adim "18) Koda bir satır daha ekle" 'echo "# bir satir daha" >> app.py'
adim "19) Doğru sıra: pip katmanı cache'ten gelir" 'time docker build -q -t myapp:1.0 .'

adim "20) Kötü image: root" 'docker run --rm myapp:bad whoami'
adim "21) Root sistem dosyalarına yazabilir" 'docker run --rm myapp:bad touch /etc/hacked && echo "root: /etc yazılabilir!"'
adim "22) Doğru image: kullanıcı 1001" 'docker run --rm myapp:1.0 id'
adim "23) Sistem dosyasına yazamaz" 'docker run --rm myapp:1.0 touch /etc/hacked'

echo
echo "Bitti! Temizlik için: ./temizlik.sh"
