# Bölüm 6 · Registry: tag, push, pull ve latest tuzağı (Final)

Kendi registry'mizi kurup image'ı gönderip çekiyoruz. Sonra `latest` etiketinin iki sunucuda nasıl iki farklı sürüm çalıştırdığını canlı görüyoruz.

| Dosya | Ne işe yarar? |
|---|---|
| [`app.py`](app.py) | Sürüm numarasını söyleyen Flask uygulaması |
| [`Dockerfile`](Dockerfile) | `ARG SURUM` ile build sırasında sürüm verilir |
| [`demo.sh`](demo.sh) | Videodaki komutları aynı sırayla adım adım çalıştırır (5001, 5011, 5012 portları) |
| [`temizlik.sh`](temizlik.sh) | Registry, sunucu-a, sunucu-b ve myapp image'larını siler |

```bash
cd docker-dersleri && git pull
cd bolum-6-registry
./demo.sh
```

## Bölümler

| Süre | Konu |
|---|---|
| 0:00 | Giriş |
| 0:19 | Registry nedir? Image adının anatomisi |
| 0:51 | Kendi registry'mizi kuruyoruz |
| 1:35 | Push ve pull |
| 2:41 | latest tuzağı |
| 4:06 | Digest ve gerçek hayatta registry |
| 5:25 | Seri kapanışı |

---

## Image adının anatomisi

```
docker.io / library/nginx : latest
 registry    repository     etiket (tag)
```

Registry yazmazsan Docker, Docker Hub'a (`docker.io`) gider. Bizim image'larımız `localhost:5001/...` ile başlıyor.

## Kendi registry'miz

```bash
docker run -d -p 5001:5000 --name registry registry:2
docker build -q --build-arg SURUM=1.0 -t myapp:1.0 .
docker tag myapp:1.0 localhost:5001/myapp:1.0
docker images --format "table {{.Repository}}:{{.Tag}}\t{{.ID}}" | grep myapp   # iki isim, AYNI ID
```

> `docker tag` image'ı **kopyalamaz**, aynı image'a ikinci bir isim verir.

## Push ve pull

```bash
docker push localhost:5001/myapp:1.0
curl -s localhost:5001/v2/_catalog              # {"repositories":["myapp"]}
curl -s localhost:5001/v2/myapp/tags/list       # {"name":"myapp","tags":["1.0"]}
docker rmi localhost:5001/myapp:1.0 myapp:1.0
docker pull localhost:5001/myapp:1.0            # ortak katmanlar: Already exists
```

## latest tuzağı

```bash
docker tag localhost:5001/myapp:1.0 localhost:5001/myapp:latest && docker push localhost:5001/myapp:latest
docker run -d --name sunucu-a -p 5011:5000 localhost:5001/myapp:latest      # dün

docker build -q --build-arg SURUM=1.1 -t localhost:5001/myapp:1.1 .
docker tag localhost:5001/myapp:1.1 localhost:5001/myapp:latest
docker push -q localhost:5001/myapp:1.1 && docker push -q localhost:5001/myapp:latest
docker pull -q localhost:5001/myapp:latest && docker run -d --name sunucu-b -p 5012:5000 localhost:5001/myapp:latest   # bugün

echo "sunucu A: $(curl -s localhost:5011)"      # sunucu A: Merhaba! Ben sürüm 1.0
echo "sunucu B: $(curl -s localhost:5012)"      # sunucu B: Merhaba! Ben sürüm 1.1
docker ps --format "table {{.Names}}\t{{.Image}}" --filter name=sunucu
```

> `latest` bir sürüm değil, **yeri değişen bir etiket**. Aynı komut, aynı etiket, iki farklı uygulama.

## Digest

```bash
docker images --digests --format "table {{.Repository}}:{{.Tag}}\t{{.Digest}}" | grep 5001
docker run --rm localhost:5001/myapp@sha256:<digest> env | grep SURUM
```

> Canlı ortamda: **sürüm etiketi** (`1.1`, git commit) ya da **digest**. `latest` asla.

## Gerçek hayatta

- **Docker Hub:** herkese açık, ücretsiz planda pull limiti var
- **Quay, GitHub Container Registry**
- **Harbor:** şirket içi, güvenlik taraması ve imza
- **OpenShift dahili registry**
- Registry'ler image'daki paketleri tarar ve bilinen açıkları (CVE) listeler. Slim image = daha az paket = daha az açık.

## Ödev

Kendi registry'ni kur, uygulamanı 1.0 ve 1.1 olarak push et, latest tuzağını kendin dene. İki sunucunun cevabını yorumlara yaz.

## Temizlik

```bash
./temizlik.sh
```
