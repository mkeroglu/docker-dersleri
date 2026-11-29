#!/usr/bin/env bash
# Sıfırdan Docker · Bölüm 4 — videodaki komutları sırayla çalıştırır.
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
# postgres açılana kadar bekle (ilk açılışta init yapar, ~10 sn)
bekle() { until docker exec "$1" pg_isready -U postgres -q 2>/dev/null && docker logs "$1" 2>&1 | grep -q "listening on IPv4"; do sleep 1; done; }
export -f bekle

echo "=== Container'ı sildim, veri gitti ==="
adim "1) Postgres başlat (şifre -e ile)" 'docker run -d --name db -e POSTGRES_PASSWORD=ders postgres:16'
adim "2) Tablo + not yaz" 'bekle db; docker exec db psql -U postgres -c "CREATE TABLE notlar(t text); INSERT INTO notlar VALUES ('"'"'ilk not'"'"');"'
adim "3) Oku" 'docker exec db psql -U postgres -c "SELECT * FROM notlar;"'
adim "4) Sil ve aynı komutla yeniden başlat" 'docker rm -f db && docker run -d --name db -e POSTGRES_PASSWORD=ders postgres:16'
adim "5) Not nerede? (relation does not exist)" 'bekle db; docker exec db psql -U postgres -c "SELECT * FROM notlar;"'
adim "6) Sahipsiz kalan anonim volume'lar" 'docker volume ls'

echo; echo "=== Named volume ==="
adim "7) Volume oluştur" 'docker rm -f db && docker volume create pgdata'
adim "8) Volume ile başlat" 'docker run -d --name db -e POSTGRES_PASSWORD=ders -v pgdata:/var/lib/postgresql/data postgres:16'
adim "9) Tablo + not yaz" 'bekle db; docker exec db psql -U postgres -c "CREATE TABLE notlar(t text); INSERT INTO notlar VALUES ('"'"'ilk not'"'"');"'
adim "10) Sil, aynı volume ile yeniden başlat" 'docker rm -f db && docker run -d --name db -e POSTGRES_PASSWORD=ders -v pgdata:/var/lib/postgresql/data postgres:16'
adim "11) Not yerinde mi?" 'bekle db; docker exec db psql -U postgres -c "SELECT * FROM notlar;"'
adim "12) Volume diskte nerede?" 'docker volume inspect pgdata --format "{{.Mountpoint}}"'

echo; echo "=== Bind mount ve SELinux ==="
adim "13) Bir dosya oluştur" 'echo "Merhaba bind mount" > not.txt'
adim "14) Klasörü bağla ve oku (Fedora/RHEL'de: Permission denied)" 'docker run --rm -v $PWD:/veri alpine:3.20 cat /veri/not.txt'
adim "15) SELinux açık mı? (getenforce yoksa SELinux yok demektir)" 'getenforce 2>/dev/null || echo "SELinux yok"'
adim "16) Dosyanın SELinux etiketi" 'ls -Z not.txt'
adim "17) :Z ile bağla" 'docker run --rm -v $PWD:/veri:Z alpine:3.20 cat /veri/not.txt'
adim "18) Etiket değişti" 'ls -Z not.txt'
adim "19) Container root olarak yazar → dosya root'a ait" 'docker run --rm -v $PWD:/veri:Z alpine:3.20 sh -c "echo containerdan > /veri/geri.txt" && ls -l geri.txt'
adim "20) Kendi kullanıcınla yazamazsın" 'echo "ekle" >> geri.txt'
adim "21) Çözüm: --user \$(id -u)" 'docker run --rm --user $(id -u) -v $PWD:/veri:Z alpine:3.20 sh -c "echo benim > /veri/benim.txt" && ls -l benim.txt'

echo; echo "=== Container'lar birbirini nasıl bulur? ==="
adim "22) db1 varsayılan ağda" 'docker run -d --name db1 -e POSTGRES_PASSWORD=ders postgres:16'
adim "23) İsimle ping: bad address" 'docker run --rm alpine:3.20 ping -c1 -W2 db1'
adim "24) Kendi ağımız" 'docker network create ders-ag'
adim "25) db2 bu ağda" 'docker run -d --name db2 --network ders-ag -e POSTGRES_PASSWORD=ders postgres:16'
adim "26) İsimle ping: çalışır" 'docker run --rm --network ders-ag alpine:3.20 ping -c1 db2'
adim "27) -p olmadan veritabanına bağlan" 'bekle db2; docker run --rm --network ders-ag postgres:16 pg_isready -h db2'

echo; echo "=== Env değişkenleri ve şifreler ==="
adim "28) Ortam değişkenleri" "docker run --rm -e ORTAM=prod -e SURUM=1.2 alpine:3.20 sh -c 'echo ortam=\$ORTAM surum=\$SURUM'"
adim "29) Şifreyi env ile ver" 'docker run -d --name gizli -e DB_PASS=gizli123 alpine:3.20 sleep 60'
adim "30) inspect ile herkes görür" 'docker inspect gizli --format "{{json .Config.Env}}"'
adim "31) Şifreyi Dockerfile'a gömmek (YANLIŞ)" 'cat Dockerfile.sifre'
adim "32) Build" 'docker build -q -f Dockerfile.sifre -t sifreli .'
adim "33) history ile şifre okunur" 'docker history sifreli --format "{{.CreatedBy}}" | head -3'

echo
echo "Bitti! Temizlik için: ./temizlik.sh"
