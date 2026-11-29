#!/usr/bin/env bash
# Sıfırdan Docker · Bölüm 3 — videodaki komutları sırayla çalıştırır.
# Kullanım:  ./demo.sh            (adım adım, her adımda Enter)
#            ./demo.sh --hepsi    (beklemeden hepsi)
# Not: Vaka 3 app.py'yi düzeltir; demo sonunda app.py eski (hatalı) haline döner.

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

echo "=== Vaka 1: container hemen kapanıyor ==="
adim "1) Hatalı Dockerfile: son satırda ap.py" 'cat Dockerfile.hata'
adim "2) Build" 'docker build -q -f Dockerfile.hata -t myapp:hata .'
adim "3) Çalıştır: ID döndü ama..." 'docker run -d --name app2 myapp:hata'
adim "4) Bir saniye bekle ve -a ile bak: Exited (2)" 'sleep 1; docker ps -a --filter name=app2'
adim "5) Sebep loglarda" 'docker logs app2'

echo; echo "=== Çıkış kodları: docker stop neden 10 saniye? ==="
adim "6) 5 dakika uyuyan container" 'docker run -d --name uyku alpine sleep 300'
adim "7) Durdur ve süreyi ölç (~10 sn)" 'time docker stop uyku'
adim "8) Çıkış kodu 137 = SIGKILL" 'docker ps -a --filter name=uyku --format "{{.Names}}  {{.Status}}"'

echo; echo "=== Vaka 2: bellekten ölmek (OOM) ==="
adim "9) 30 MB sınır, 200 MB iste" 'docker run --name bellek -m 30m python:3.12-slim python -c "a = bytearray(200_000_000)"; echo "cikis kodu: $?"'
adim "10) 137'nin sebebi: OOMKilled" 'docker inspect bellek --format "OOMKilled={{.State.OOMKilled}} ExitCode={{.State.ExitCode}}"'

echo; echo "=== Vaka 3: ayakta ama erişilemiyor ==="
adim "11) app.py son satır: host=127.0.0.1" 'tail -1 app.py'
adim "12) Build ve çalıştır" 'docker build -q -t myapp:1.0 . && docker run -d -p 5000:5000 --name app myapp:1.0'
adim "13) Durum: Up, port açık" 'docker ps --filter name=^app$ --format "{{.Names}}  {{.Status}}  {{.Ports}}"'
adim "14) İstek: cevap yok (curl 56)" 'sleep 2; curl -s localhost:5000; echo "cikis kodu: $?"'
adim "15) Sebep loglarda: Running on http://127.0.0.1:5000" 'docker logs app'
adim "16) Düzelt: 0.0.0.0" 'sed -i "s/127.0.0.1/0.0.0.0/" app.py && grep host app.py'
adim "17) Yeniden build" 'docker rm -f app && docker build -q -t myapp:1.1 .'
adim "18) Çalıştır ve istek at" 'docker run -d -p 5000:5000 --name app myapp:1.1 && sleep 2 && curl -s localhost:5000'

echo; echo "=== İçine bakmak: exec, top, inspect ==="
adim "19) Dosyalar yerinde mi?" 'docker exec app ls /app'
adim "20) Ortam değişkenleri" 'docker exec app env | grep -E "PYTHON_VERSION|HOME"'
adim "21) İçeriden cevap var mı?" "docker exec app python -c \"import urllib.request;print(urllib.request.urlopen('http://localhost:5000').read().decode())\""
adim "22) Container'ın işlemleri" 'docker top app'
adim "23) Aynı işlem ana makinede (Docker Desktop'ta görünmez, VM'in içindedir)" 'ps -ef | grep "[p]ython app.py"'
adim "24) IP ve kullanıcı" 'docker inspect app --format "IP={{.NetworkSettings.Networks.bridge.IPAddress}}  User={{.Config.User}}"'

echo; echo "=== Sinyaller: --init ==="
adim "25) JSON CMD ile bile stop ~10 sn (PID 1 SIGTERM'i yok sayar)" 'time docker stop app'
adim "26) Çıkış kodu 137" 'docker ps -a --filter name=^app$ --format "{{.Names}}  {{.Status}}"'
adim "27) --init ile başlat" 'docker run -d --init --name app-init myapp:1.1'
adim "28) PID 1 artık docker-init" 'docker top app-init'
adim "29) Stop: ~0.7 sn" 'time docker stop app-init'
adim "30) Çıkış kodu 143 = SIGTERM ile düzgün kapandı" 'docker ps -a --filter name=app-init --format "{{.Names}}  {{.Status}}"'

echo; echo "=== Restart döngüsü ==="
adim "31) Hatalı image + restart politikası" 'docker run -d --name app-r --restart unless-stopped myapp:hata'
adim "32) 6 saniye sonra durum" 'sleep 6; docker ps -a --filter name=app-r --format "{{.Names}}  {{.Status}}"'
adim "33) Kaç kez yeniden başladı?" 'docker inspect app-r --format "RestartCount={{.RestartCount}}"'

echo
echo "Bitti! Temizlik için: ./temizlik.sh"
