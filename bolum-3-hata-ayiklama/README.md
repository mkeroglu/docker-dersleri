# Bölüm 3 · Hata ayıklama: kapanan, erişilemeyen, ölen container'lar

| Dosya | Ne işe yarar? |
|---|---|
| [`Dockerfile.hata`](Dockerfile.hata) | Bilerek hatalı: `CMD ["python", "ap.py"]` (dosya yok) |
| [`app.py`](app.py) | Bilerek hatalı: `host="127.0.0.1"` (dışarıdan erişilemez) |
| [`Dockerfile`](Dockerfile) | Bölüm 2'deki doğru Dockerfile |
| [`demo.sh`](demo.sh) | Videodaki komutları aynı sırayla adım adım çalıştırır (sonunda app.py'yi geri alır) |
| [`temizlik.sh`](temizlik.sh) | Bu bölümün container ve image'larını siler |

```bash
cd docker-dersleri && git pull
cd bolum-3-hata-ayiklama
./demo.sh
```

## Bölümler

| Süre | Konu |
|---|---|
| 0:00 | Giriş |
| 0:17 | Vaka 1: container hemen kapanıyor |
| 1:29 | Çıkış kodları ve docker stop'un 10 saniyesi |
| 2:46 | Vaka 2: bellekten ölmek (OOM) |
| 3:17 | Vaka 3: ayakta ama erişilemiyor |
| 5:02 | İçine bakmak: exec, top, inspect |
| 6:50 | Restart döngüsü ve özet |

> **Hata ayıklama sırası:** `docker ps -a` (çıkış kodu) → `docker logs` (sebep) → `docker inspect` (ayarlar) → `docker exec` (içeriden kontrol)
> Kubernetes'te de aynı: `kubectl get pods` → `logs` → `describe` → `exec`

---

## Vaka 1: container hemen kapanıyor

```bash
docker build -q -f Dockerfile.hata -t myapp:hata .
docker run -d --name app2 myapp:hata      # ID döndü = "başlattım", "çalışıyor" değil
docker ps -a --filter name=app2           # Exited (2)
docker logs app2
# python: can't open file '/app/ap.py': [Errno 2] No such file or directory
```

**Kural:** container, içindeki ana işlem (PID 1) yaşadığı sürece yaşar.

## Çıkış kodları

| Kod | Anlamı |
|---|---|
| `0` | Normal bitti |
| `1` / `2` | Uygulama hatası |
| `137` | SIGKILL: zorla öldürüldü (128 + 9) |
| `143` | SIGTERM ile kapandı (128 + 15) |

```bash
docker run -d --name uyku alpine sleep 300
time docker stop uyku                     # real 0m10.4s
docker ps -a --filter name=uyku           # Exited (137)
```

`docker stop` önce **SIGTERM** gönderir, **10 saniye** bekler, sonra **SIGKILL** gönderir. Linux'ta PID 1, kendisi bir karşılık tanımlamadıkça SIGTERM'i yok sayar.

## Vaka 2: bellekten ölmek (OOM)

```bash
docker run --name bellek -m 30m python:3.12-slim python -c "a = bytearray(200_000_000)"; echo "cikis kodu: $?"
# cikis kodu: 137
docker inspect bellek --format "OOMKilled={{.State.OOMKilled}} ExitCode={{.State.ExitCode}}"
# OOMKilled=true ExitCode=137
```

> 137 gördüysen `inspect` ile `OOMKilled` alanına bak. Kubernetes'te de aynı isimle karşına çıkar.

## Vaka 3: ayakta ama erişilemiyor

```bash
docker build -q -t myapp:1.0 .
docker run -d -p 5000:5000 --name app myapp:1.0
curl -s localhost:5000; echo "cikis kodu: $?"   # cikis kodu: 56
docker logs app                                 # Running on http://127.0.0.1:5000
```

Container `Up`, port açık, ama uygulama sadece **127.0.0.1**'i dinliyor. Dışarıdan gelen istek container'ın **eth0** arayüzüne gelir, orada kimse dinlemiyor.

```bash
sed -i "s/127.0.0.1/0.0.0.0/" app.py
docker rm -f app && docker build -q -t myapp:1.1 .
docker run -d -p 5000:5000 --name app myapp:1.1
curl -s localhost:5000                          # Merhaba Docker!
```

> **Kural:** container içinde uygulamayı her zaman `0.0.0.0` ile dinlet.

## İçine bakmak

```bash
docker exec app ls /app
docker exec app env | grep -E "PYTHON_VERSION|HOME"
docker exec app python -c "import urllib.request;print(urllib.request.urlopen('http://localhost:5000').read().decode())"
docker exec -it app sh                           # etkileşimli kabuk
docker top app                                   # container'ın işlemleri
ps -ef | grep "[p]ython app.py"                  # aynı PID ana makinede!
docker inspect app --format "IP={{.NetworkSettings.Networks.bridge.IPAddress}}  User={{.Config.User}}"
```

## Sinyaller: `--init`

```bash
time docker stop app                  # JSON CMD ile bile ~10 sn, Exited (137)
docker run -d --init --name app-init myapp:1.1
docker top app-init                   # PID 1: /sbin/docker-init -- python app.py
time docker stop app-init             # ~0.7 sn, Exited (143)
```

CMD'yi JSON formunda yazmak sinyalin uygulamaya **ulaşmasını** sağlar. Ama uygulama PID 1 ise ve SIGTERM için bir karşılık tanımlamadıysa sinyal yok sayılır. `--init`, PID 1'e küçük bir init işlemi (tini) koyar ve sinyali uygulamaya iletir.

## Restart döngüsü

```bash
docker run -d --name app-r --restart unless-stopped myapp:hata
sleep 6; docker ps -a --filter name=app-r       # Restarting (2)
docker inspect app-r --format "RestartCount={{.RestartCount}}"   # RestartCount=6
```

Restart politikası hatayı **çözmez**, sadece yeniden dener. Kubernetes karşılığı: `CrashLoopBackOff`.

## Ödev

`Dockerfile.hata` ile kendi restart döngünü oluştur, sebebi sadece `ps -a` ve `logs` ile bul. Kendi uygulamanı `--init` ile ve `--init` olmadan durdur, iki süreyi yorumlara yaz.

## Temizlik

```bash
./temizlik.sh
```
