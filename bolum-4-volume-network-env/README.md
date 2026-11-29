# Bölüm 4 · Volume, bind mount, network ve env

| Dosya | Ne işe yarar? |
|---|---|
| [`Dockerfile.sifre`](Dockerfile.sifre) | **Yanlış örnek:** `ENV DB_PASS=...` ile image'a gömülen şifre |
| [`demo.sh`](demo.sh) | Videodaki komutları aynı sırayla adım adım çalıştırır |
| [`temizlik.sh`](temizlik.sh) | Bu bölümün container, volume, ağ ve dosyalarını siler |

```bash
cd docker-dersleri && git pull
cd bolum-4-volume-network-env
./demo.sh
```

## Bölümler

| Süre | Konu |
|---|---|
| 0:00 | Giriş |
| 0:12 | Container'ı sildim, veri gitti |
| 1:30 | Named volume: kalıcı veri |
| 2:37 | Bind mount ve SELinux |
| 4:20 | Container'lar birbirini nasıl bulur? |
| 5:32 | Env değişkenleri ve şifreler |
| 6:21 | Özet ve ödev |

---

## 1. Container'ı sildim, veri gitti

```bash
docker run -d --name db -e POSTGRES_PASSWORD=ders postgres:16
docker exec db psql -U postgres -c "CREATE TABLE notlar(t text); INSERT INTO notlar VALUES ('ilk not');"
docker exec db psql -U postgres -c "SELECT * FROM notlar;"        #  ilk not
docker rm -f db && docker run -d --name db -e POSTGRES_PASSWORD=ders postgres:16
docker exec db psql -U postgres -c "SELECT * FROM notlar;"        # ERROR: relation "notlar" does not exist
docker volume ls                                                   # rastgele isimli anonim volume'lar!
```

> Postgres image'ı veri klasörü için kendiliğinden bir **anonim volume** açar. `docker rm -f` container'ı siler ama anonim volume ortada (sahipsiz) kalır. Yeni container onu tanımaz, yeni ve boş bir tane açar. Anonim volume'ları da silmek için: `docker rm -f -v db`.

## 2. Named volume

```bash
docker volume create pgdata
docker run -d --name db -e POSTGRES_PASSWORD=ders -v pgdata:/var/lib/postgresql/data postgres:16
# ... tablo + not yaz ...
docker rm -f db && docker run -d --name db -e POSTGRES_PASSWORD=ders -v pgdata:/var/lib/postgresql/data postgres:16
docker exec db psql -U postgres -c "SELECT * FROM notlar;"        #  ilk not  ✓
docker volume inspect pgdata --format "{{.Mountpoint}}"            # /var/lib/docker/volumes/pgdata/_data
```

| Parça | Anlamı |
|---|---|
| `-v pgdata` | Bağlanacak volume'un adı |
| `:/var/lib/postgresql/data` | Container içindeki klasör |

Container'ı silmek volume'a dokunmaz. Volume'u silmek için `docker volume rm pgdata`.

## 3. Bind mount ve SELinux

```bash
echo "Merhaba bind mount" > not.txt
docker run --rm -v $PWD:/veri alpine:3.20 cat /veri/not.txt       # Permission denied (Fedora/RHEL/CentOS)
getenforce                                                          # Enforcing
ls -Z not.txt                                                       # ...user_home_t...
docker run --rm -v $PWD:/veri:Z alpine:3.20 cat /veri/not.txt     # Merhaba bind mount
ls -Z not.txt                                                       # ...container_file_t...
```

- **`:Z`** klasörü bu container için yeniden etiketler. `/home`, `/usr` gibi sistem klasörlerinde **asla** kullanma.
- Etiketi geri almak için: `sudo restorecon -RF .`
- Ubuntu, Debian ve Docker Desktop'ta SELinux yoktur, bu hatayı görmezsin.

```bash
docker run --rm -v $PWD:/veri:Z alpine:3.20 sh -c "echo containerdan > /veri/geri.txt" && ls -l geri.txt   # root root
echo "ekle" >> geri.txt                                                                                       # Permission denied
docker run --rm --user $(id -u) -v $PWD:/veri:Z alpine:3.20 sh -c "echo benim > /veri/benim.txt" && ls -l benim.txt   # senin kullanıcın
```

> **Volume:** veri için. **Bind mount:** geliştirme (kodu canlı bağlamak) ve config için.

## 4. Container'lar birbirini nasıl bulur?

```bash
docker run -d --name db1 -e POSTGRES_PASSWORD=ders postgres:16
docker run --rm alpine:3.20 ping -c1 -W2 db1                       # ping: bad address 'db1'
docker network create ders-ag
docker run -d --name db2 --network ders-ag -e POSTGRES_PASSWORD=ders postgres:16
docker run --rm --network ders-ag alpine:3.20 ping -c1 db2         # 64 bytes from 172.18.0.2
docker run --rm --network ders-ag postgres:16 pg_isready -h db2    # db2:5432 - accepting connections
```

- Varsayılan **bridge** ağında isimle bulma yoktur, sadece IP ile (IP de değişebilir).
- **Kendi ağında** Docker'ın iç DNS'i çalışır: container adı = host adı.
- Aynı ağdaki container'lar birbirine **`-p` olmadan** ulaşır. `-p` sadece dış dünya için.
- Uygulamada veritabanı adresine IP değil **servis adı** yaz. Kubernetes Service mantığı da aynı.

## 5. Env değişkenleri ve şifreler

```bash
docker run --rm -e ORTAM=prod -e SURUM=1.2 alpine:3.20 sh -c 'echo ortam=$ORTAM surum=$SURUM'
docker run -d --name gizli -e DB_PASS=gizli123 alpine:3.20 sleep 60
docker inspect gizli --format "{{json .Config.Env}}"               # ["DB_PASS=gizli123", ...]
docker build -q -f Dockerfile.sifre -t sifreli .
docker history sifreli --format "{{.CreatedBy}}" | head -3          # ENV DB_PASS=gizli123
```

> **Kural:** şifreyi asla image'a gömme. Gerçek şifreler için Docker/Compose secrets, Kubernetes Secret ya da Vault kullan.

## Ödev

`pgdata` volume'u ile postgres'i başlat ve bir tablo oluştur. Container'ı sil, yeniden başlat; verin duruyor mu? Sonra kendi ağını kur ve ikinci bir container'dan `pg_isready -h` ile isimle bağlan.

## Temizlik

```bash
./temizlik.sh
```
