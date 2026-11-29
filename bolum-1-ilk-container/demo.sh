#!/usr/bin/env bash
# Sıfırdan Docker · Bölüm 1 — videodaki komutları sırayla çalıştırır.
# Her adımda komutu gösterir, Enter'a basınca çalıştırır.
# Kullanım:  ./demo.sh            (adım adım)
#            ./demo.sh --hepsi    (beklemeden hepsini çalıştır)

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

adim "1) İlk container: image yoksa Docker Hub'dan indirir, çalıştırır, çıkar" \
  'docker run hello-world'

adim "2) nginx web sunucusu: arka planda (-d), 8080 -> 80 port yönlendirme, adı web" \
  'docker run -d -p 8080:80 --name web nginx'

adim "3) Çalışan container'lar" \
  'docker ps'

adim "4) Kendi makinemizin 8080 portuna istek at" \
  'curl -s localhost:8080 | head -4'

echo; echo "   Tarayıcıda http://localhost:8080 adresini aç: 'Welcome to nginx!' sayfasını görmelisin."

adim "5) Kendi sayfamızı container'ın içine kopyala" \
  'docker cp index.html web:/usr/share/nginx/html/index.html'

adim "6) Başlık değişti mi?" \
  'curl -s localhost:8080 | grep "<h1>"'

echo; echo "   Tarayıcıyı yenile: artık bizim sayfamız geliyor."

adim "7) Aynı image'dan ikinci web sunucusu, bu sefer 8081'de" \
  'docker run -d -p 8081:80 --name web2 nginx'

adim "8) İkisini yan yana gör" \
  'docker ps --format "table {{.Names}}\t{{.Ports}}"'

adim "9) Üçüncüsüne de 8080 verelim (BİLEREK HATA: port is already allocated)" \
  'docker run -d -p 8080:80 --name web3 nginx'

adim "10) web'i durdur (silinmez)" \
  'docker stop web'

adim "11) docker ps sadece çalışanları gösterir" \
  'docker ps'

adim "12) -a ile hepsi: Exited ve Created olanlar dahil" \
  'docker ps -a'

adim "13) Durmuş container'ı geri başlat" \
  'docker start web'

adim "14) Hepsini sil (-f: çalışıyorsa önce durdurur)" \
  'docker rm -f web web2 web3'

adim "15) Bilgisayardaki image'lar" \
  'docker images'

adim "16) nginx image'ının katmanları" \
  'docker history nginx --format "{{.Size}}\t{{.CreatedBy}}" | cut -c1-70 | head -8'

adim "17) Bir sonraki bölüm için image indir" \
  'docker pull python:3.12-slim'

echo
echo "Bitti! Ödev: httpd image'ını 9090 portunda çalıştır, tarayıcıda 'It works!' yazısını gör."
