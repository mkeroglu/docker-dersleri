# Bölüm 2 · Dockerfile: 1.65 GB'lık image'ı 196 MB'a indirmek

| Dosya | Ne işe yarar? |
|---|---|
| [`app.py`](app.py) | Flask ile minik web uygulaması (5000 portu) |
| [`requirements.txt`](requirements.txt) | Tek bağımlılık: `flask==3.0.3` |
| [`Dockerfile.kotu`](Dockerfile.kotu) | İlk deneme: **1.65 GB**, root, `latest` |
| [`Dockerfile.yanlis`](Dockerfile.yanlis) | slim ama yanlış sıra: her kod değişikliğinde `pip install` baştan |
| [`Dockerfile`](Dockerfile) | Doğrusu: **196 MB**, hızlı cache, `USER 1001` |
| [`.dockerignore`](.dockerignore) | Build context'e girmeyecek dosyalar |
| [`demo.sh`](demo.sh) | Videodaki komutları aynı sırayla adım adım çalıştırır |
| [`temizlik.sh`](temizlik.sh) | Bu bölümün container ve image'larını siler |

```bash
cd docker-dersleri && git pull
cd bolum-2-dockerfile
./demo.sh
```

## Bölümler

| Süre | Konu |
|---|---|
| 0:00 | Giriş |
| 0:16 | Uygulamamız ve ilk Dockerfile |
| 2:31 | Neden 1.65 GB? |
| 3:50 | Doğru Dockerfile, satır satır |
| 5:46 | Katman cache'i: build neden yavaş? |
| 7:20 | Root ile çalıştırmak |
| 8:31 | Özet ve ödev |

---

## 1. İlk Dockerfile

```dockerfile
FROM python
COPY . .
RUN pip install -r requirements.txt
CMD python app.py
```

| Talimat | Ne zaman çalışır? |
|---|---|
| `FROM` | Temel image. Bizim image'ımız bunun üstüne kurulur. |
| `COPY` | Dosyaları image'ın içine kopyalar. |
| `RUN` | **Build sırasında bir kez** çalışır, sonucu image'a yazılır. |
| `CMD` | **Her container başlarken** çalışır. |

```bash
docker build -f Dockerfile.kotu -t myapp:bad .
docker images myapp
```

| Parça | Anlamı |
|---|---|
| `-f Dockerfile.kotu` | Hangi Dockerfile kullanılacak (yazmazsan `Dockerfile`) |
| `-t myapp:bad` | Image adı ve etiketi |
| `.` | Build context: Docker'a gönderilen klasör |

```
IMAGE       ID             DISK USAGE   CONTENT SIZE
myapp:bad   a8d08902f26c       1.65GB          426MB
```

## 2. Neden 1.65 GB?

```bash
docker run --rm myapp:bad python --version   # Python 3.15.2 → latest geldi
docker run --rm myapp:bad ls /               # app.py köke dağılmış
```

1. **`FROM python`**: tam Debian + derleyiciler. Etiket yok, yani `latest`. Bugün 3.15, yarın başka bir sürüm.
2. **`WORKDIR` yok**: dosyalar image'ın köküne kopyalandı.
3. **CMD shell formunda**: `docker stop` sinyali uygulamaya ulaşmaz (Bölüm 3'te ölçüyoruz).
4. **`USER` yok**: container root olarak çalışır.

## 3. Doğru Dockerfile

```dockerfile
FROM python:3.12-slim                                # sabit sürüm + slim
WORKDIR /app                                         # çalışma klasörü
COPY requirements.txt .                              # önce sadece bağımlılık dosyası
RUN pip install --no-cache-dir -r requirements.txt   # pip önbelleği image'a girmez
COPY . .                                             # sonra kod
USER 1001                                            # root değil
CMD ["python", "app.py"]                             # JSON (exec) formu
```

```bash
docker build -t myapp:1.0 .
docker images myapp
docker run -d -p 5000:5000 --name app myapp:1.0
curl localhost:5000        # Merhaba Docker!
```

```
myapp:1.0   431422070415        196MB         48.3MB
myapp:bad   a8d08902f26c       1.65GB          426MB
```

## 4. Katman cache'i

```bash
docker build -q -f Dockerfile.yanlis -t myapp:yanlis .    # cache'i hazırla
echo "# yeni satir" >> app.py
time docker build -q -f Dockerfile.yanlis -t myapp:yanlis .   # real 0m12.2s
echo "# bir satir daha" >> app.py
time docker build -q -t myapp:1.0 .                            # real 0m3.4s
```

> **Kural:** bir katman değişirse, ondan sonraki bütün katmanlar yeniden çalışır.
> **Az değişen üstte, çok değişen altta.** Önce `requirements.txt` + `pip install`, en son kod.

## 5. Root ile çalıştırmak

```bash
docker run --rm myapp:bad whoami                     # root
docker run --rm myapp:bad touch /etc/hacked && echo "root: /etc yazılabilir!"
docker run --rm myapp:1.0 id                         # uid=1001 gid=0(root)
docker run --rm myapp:1.0 touch /etc/hacked          # Permission denied
```

> **OpenShift notu:** OpenShift root isteyen container'ları varsayılan olarak çalıştırmaz. Her container'a rastgele bir UID verir ama grup her zaman 0 olur. Bu yüzden kurumsal image'larda dosyalar root grubuna yazılabilir yapılır.

## Ödev

Kendi uygulaman için bir Dockerfile yaz. Önce ilk aklına gelen haliyle, sonra bu bölümdekilerle build al. İki image boyutunu videonun yorumlarına yaz.

## Temizlik

```bash
./temizlik.sh
```
