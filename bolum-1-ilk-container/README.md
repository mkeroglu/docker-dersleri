# Bölüm 1 · Docker nedir? İlk container'lar

## İlk container

```bash
docker run hello-world
```

## Web sunucusu ve port yönlendirme

```bash
docker run -d -p 8080:80 --name web nginx
docker ps
curl localhost:8080
```

`-p 8080:80` → **sol** senin makinen, **sağ** container. Tarayıcıda `http://localhost:8080` adresini aç.

## Kendi sayfamızı yayınlamak

```bash
cd bolum-1-ilk-container
docker cp index.html web:/usr/share/nginx/html/index.html
```

Tarayıcıyı yenile, artık bizim [index.html](index.html) sayfamız geliyor.

## Port çakışması

```bash
docker run -d -p 8081:80 --name web2 nginx   # çalışır
docker run -d -p 8080:80 --name web3 nginx   # hata: port is already allocated
```

## Yaşam döngüsü

```bash
docker stop web      # durdur (silinmez)
docker ps            # sadece çalışanlar
docker ps -a         # hepsi (Exited olanlar dahil)
docker start web     # geri başlat
docker rm -f web web2 web3
```

## Image ve katmanlar

```bash
docker images
docker history nginx
docker pull python:3.12-slim
```

## Ödev

`httpd` (Apache) image'ını `9090` portunda çalıştır. Tarayıcıda `localhost:9090` adresini aç, "It works!" yazısını gör. Sonra `docker ps` çıktısını yorumlara yapıştır.
