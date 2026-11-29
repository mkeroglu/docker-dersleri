# Bölüm 3 · Hata ayıklama

## Vaka 1: container hemen kapanıyor

`Dockerfile.hata` içinde dosya adı yanlış (`ap.py`).

```bash
docker build -f Dockerfile.hata -t myapp:hata .
docker run -d --name app2 myapp:hata
docker ps -a --filter name=app2   # Exited (2)
docker logs app2
```

## Vaka 2: bellekten ölüyor (OOMKilled)

```bash
docker run --name bellek -m 30m python:3.12-slim python -c "a = bytearray(200*1024*1024)"
docker inspect bellek --format "OOMKilled={{.State.OOMKilled}} ExitCode={{.State.ExitCode}}"
```

## Vaka 3: ayakta ama erişilemiyor

`app.py` içinde `host="127.0.0.1"` var. Container içinde sadece kendi kendine dinler.

```bash
docker build -t myapp:1.0 .
docker run -d -p 5000:5000 --name app myapp:1.0
curl localhost:5000          # cevap yok
sed -i "s/127.0.0.1/0.0.0.0/" app.py
docker rm -f app && docker build -q -t myapp:1.1 .
docker run -d -p 5000:5000 --name app myapp:1.1
curl localhost:5000          # Merhaba Docker!
```

## Container'ın içine bakmak

```bash
docker exec app ls /app
docker exec app env
docker top app
docker inspect app --format "{{.NetworkSettings.Networks.bridge.IPAddress}}"
```
