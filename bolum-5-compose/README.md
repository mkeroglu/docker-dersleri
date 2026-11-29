# Bölüm 5 · Docker Compose

Flask + Redis ziyaret sayacı. Tek komutla ayağa kalkar.

```bash
docker compose up -d --build
docker compose ps
curl localhost:5000   # Bu sayfa 1. kez ziyaret edildi
curl localhost:5000   # 2. kez ...
docker compose logs web
```

## `down` ile `down -v` farkı

```bash
docker compose down        # container'lar gider, volume kalır → sayaç kaldığı yerden devam
docker compose up -d
docker compose down -v     # volume da silinir → sayaç sıfırlanır
```
