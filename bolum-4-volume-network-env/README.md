# Bölüm 4 · Volume, bind mount, network ve env

## Volume yokken veri kaybı → named volume

```bash
docker volume create pgdata
docker run -d --name db -e POSTGRES_PASSWORD=ders -v pgdata:/var/lib/postgresql/data postgres:16
# veri ekle, container'ı sil, aynı volume ile tekrar başlat → veri duruyor
```

## Bind mount ve SELinux

```bash
echo "Merhaba bind mount" > not.txt
docker run --rm -v $PWD:/veri alpine cat /veri/not.txt     # Fedora/RHEL: Permission denied
getenforce                                                  # Enforcing
docker run --rm -v $PWD:/veri:Z alpine cat /veri/not.txt   # :Z ile çalışır
```

## Container'lar birbirini nasıl bulur?

```bash
docker network create ders-ag
docker run -d --name db2 --network ders-ag -e POSTGRES_PASSWORD=ders postgres:16
docker run --rm --network ders-ag alpine getent hosts db2   # isimle bulur
docker run --rm alpine getent hosts db2                     # varsayılan ağda bulamaz
```

## Env ve şifreler

```bash
docker run -d --name gizli -e DB_PASS=gizli123 alpine sleep 60
docker inspect gizli --format "{{.Config.Env}}"   # şifre açıkça görünür!
```
