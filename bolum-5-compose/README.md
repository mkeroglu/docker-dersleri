# Bölüm 5 · Docker Compose: bütün parametreler tek dosyada

Flask + Redis ziyaret sayacı. Önce 5 ayrı `docker` komutuyla, sonra tek bir `compose.yaml` ile ayağa kaldırıyoruz.

| Dosya | Ne işe yarar? |
|---|---|
| [`app.py`](app.py) | Ziyaret sayacı; Redis adresini `REDIS_HOST` ortam değişkeninden okur |
| [`Dockerfile`](Dockerfile) | Bölüm 2'deki doğru Dockerfile |
| [`compose.yaml`](compose.yaml) | web + redis + volume, tek dosya |
| [`compose-saglik.yaml`](compose-saglik.yaml) | Aynısı + redis healthcheck + `condition: service_healthy` |
| [`demo.sh`](demo.sh) | Videodaki komutları aynı sırayla adım adım çalıştırır |
| [`temizlik.sh`](temizlik.sh) | Bu bölümün her şeyini siler |

```bash
cd docker-dersleri && git pull
cd bolum-5-compose
./demo.sh
```

## Bölümler

| Süre | Konu |
|---|---|
| 0:00 | Giriş |
| 0:00 | Uygulama: ziyaret sayacı |
| 0:00 | compose.yaml satır satır |
| 0:00 | Tek komutla ayağa kaldırmak |
| 0:00 | down ile down -v farkı |
| 0:00 | depends_on tuzağı ve healthcheck |
| 0:00 | Özet ve ödev |

---

## Compose olmadan: 5 komut

```bash
docker network create sayac-ag
docker volume create redis-veri
docker run -d --name redis --network sayac-ag -v redis-veri:/data redis:7-alpine redis-server --appendonly yes
docker build -q -t sayac-web .
docker run -d --name web --init --network sayac-ag -p 5000:5000 -e REDIS_HOST=redis sayac-web
```

## compose.yaml ↔ docker parametreleri

| compose.yaml | docker karşılığı |
|---|---|
| `build: .` | `docker build .` |
| `init: true` | `docker run --init` (Bölüm 3) |
| `ports: - "5000:5000"` | `-p 5000:5000` |
| `environment: REDIS_HOST: redis` | `-e REDIS_HOST=redis` |
| `volumes: - redis-veri:/data` | `-v redis-veri:/data` |
| (yazmadık) | `docker network create`: Compose ağı kendisi kurar |

> Compose'da **servis adı = host adı**. Uygulamaya IP değil `redis` yazıyoruz (Bölüm 4).

## Tek komut

```bash
docker compose up -d --build
docker compose ps
curl localhost:5000          # Bu sayfa 1. kez ziyaret edildi
docker compose logs web
docker network ls --filter name=bolum-5     # bolum-5-compose_default
docker volume ls --filter name=bolum-5      # bolum-5-compose_redis-veri
```

İsimlerin başındaki `bolum-5-compose` proje adıdır (klasörün adı). Redis'in portu dışarıya açık değildir, sadece web ona ulaşır.

## down ile down -v

```bash
docker compose down          # container'lar + ağ silinir, volume KALIR → sayaç kaldığı yerden devam
docker compose up -d
docker compose down -v       # volume da silinir → sayaç 1'e döner
```

> ⚠️ Canlı ortamda `-v` yazmadan önce iki kez düşün.

## depends_on tuzağı ve healthcheck

`depends_on` sadece **başlatma sırasını** belirler. Servisin **hazır** olmasını beklemez.

```yaml
  web:
    depends_on:
      redis:
        condition: service_healthy
  redis:
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 2s
```

```bash
docker compose -f compose-saglik.yaml up -d      # redis Waiting → Healthy → web Started
docker compose -f compose-saglik.yaml ps         # redis   Up (healthy)
```

Kubernetes karşılığı: **readiness probe**.

## Ödev

`compose.yaml`'a üçüncü bir servis ekle (ör. Bölüm 4'teki postgres). Ona healthcheck yaz ve web'i `service_healthy` ile beklet. `down` ve `down -v` sonrası sayacın ne olduğunu yorumlara yaz.

## Temizlik

```bash
./temizlik.sh
```
