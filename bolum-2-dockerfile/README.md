# Bölüm 2 · Dockerfile

Basit bir Flask uygulamasını image'a çeviriyoruz.

| Dosya | Ne öğretiyor? |
|---|---|
| `Dockerfile.kotu` | `FROM python` (tam image), root kullanıcı, shell formunda CMD → **1.65 GB** |
| `Dockerfile.yanlis` | slim image ama `COPY . .` en üstte → her kod değişikliğinde `pip install` baştan |
| `Dockerfile` | slim image, önce `requirements.txt`, sonra kod, `USER 1001` → **196 MB**, hızlı cache |

```bash
docker build -f Dockerfile.kotu -t myapp:bad .
docker build -t myapp:1.0 .
docker images myapp

# cache farkını ölç
echo "# yeni satir" >> app.py
time docker build -q -f Dockerfile.yanlis -t myapp:yanlis .
echo "# bir satir daha" >> app.py
time docker build -q -t myapp:1.0 .

# root mu?
docker run --rm myapp:bad whoami
docker run --rm myapp:1.0 whoami
```
