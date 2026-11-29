# Bölüm 6 · Registry

Kendi registry'mizi çalıştırıp image gönderip çekiyoruz.

```bash
docker run -d -p 5001:5000 --name registry registry:2
docker tag myapp:1.1 localhost:5001/myapp:1.1
docker push localhost:5001/myapp:1.1
curl localhost:5001/v2/_catalog
curl localhost:5001/v2/myapp/tags/list

docker rmi localhost:5001/myapp:1.1 myapp:1.1
docker pull localhost:5001/myapp:1.1
```

## `latest` tuzağı

`latest` "en yeni" demek değildir, sadece bir etikettir. Kim en son o etiketle push ettiyse o gelir.

```bash
docker tag myapp:1.0 localhost:5001/myapp:latest && docker push localhost:5001/myapp:latest
docker tag localhost:5001/myapp:1.1 localhost:5001/myapp:latest && docker push localhost:5001/myapp:latest
# aynı isim, farklı digest → üretimde her zaman sabit sürüm etiketi kullan
```
