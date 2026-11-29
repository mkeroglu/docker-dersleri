#!/usr/bin/env bash
# Bölüm 4'te oluşturulan container, volume, ağ, image ve dosyaları siler.
# Senin diğer container ve volume'larına dokunmaz.
cd "$(dirname "$0")"
docker rm -f -v db db1 db2 gizli >/dev/null 2>&1      # -v: anonim volume'larını da sil
docker volume rm pgdata >/dev/null 2>&1
docker network rm ders-ag >/dev/null 2>&1
docker rmi sifreli >/dev/null 2>&1
rm -f not.txt geri.txt benim.txt
# :Z ile değişen SELinux etiketini geri al (SELinux varsa)
command -v restorecon >/dev/null && sudo restorecon -RF . 2>/dev/null
echo "Temizlendi."
echo "Not: Videonun 1. kısmında ortada kalan anonim volume'ları görmek için: docker volume ls"
echo "     Kullanılmayan bütün volume'ları silmek için (dikkat, hepsini siler): docker volume prune -a"
