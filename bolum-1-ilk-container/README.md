# Bölüm 1 · Docker nedir? İlk container'lar, portlar ve image katmanları

Bu klasörde videodaki her şey var:

| Dosya | Ne işe yarar? |
|---|---|
| [`demo.sh`](demo.sh) | Videodaki komutları **aynı sırayla** adım adım çalıştırır (her adımda Enter bekler) |
| [`index.html`](index.html) | nginx container'ına kopyaladığımız kendi sayfamız |
| [`temizlik.sh`](temizlik.sh) | Bu bölümde açılan container'ları siler |

```bash
git clone https://github.com/mkeroglu/docker-dersleri.git
cd docker-dersleri/bolum-1-ilk-container
chmod +x demo.sh temizlik.sh
./demo.sh           # adım adım
./demo.sh --hepsi   # beklemeden hepsi
```

## Bölümler

| Süre | Konu |
|---|---|
| 0:00 | Giriş |
| 0:25 | Docker hangi problemi çözüyor? |
| 1:45 | İlk container: hello-world |
| 3:30 | Web sunucusu ve port mantığı |
| 7:29 | Container yaşam döngüsü |
| 9:03 | Image'lar ve katmanlar |
| 10:18 | Özet ve ödev |

---

## 1. İlk container

```bash
docker run hello-world
```

- `docker`: Docker CLI (client)
- `run`: image'dan yeni bir container oluştur ve çalıştır
- `hello-world`: image adı. Etiket yazmadığın için `hello-world:latest` kullanılır.

Image bilgisayarında yoksa Docker onu **Docker Hub**'dan indirir. Akış şöyle: client → Docker daemon → registry (Docker Hub) → container.

## 2. Web sunucusu ve port mantığı

```bash
docker run -d -p 8080:80 --name web nginx
docker ps
curl -s localhost:8080 | head -4
```

| Parça | Anlamı |
|---|---|
| `-d` | Arka planda çalıştır, terminali geri ver |
| `-p 8080:80` | **Sol: senin makinen**, **sağ: container**. Makinenin 8080 portuna gelen istek container'ın 80 portuna gider. |
| `--name web` | Container'ın adı |
| `nginx` | Image adı |

Tarayıcıda **http://localhost:8080** adresini aç: "Welcome to nginx!" sayfasını göreceksin.

> Her container'ın kendi izole ağı vardır. `-p` ile port açmazsan dışarıdan ona ulaşamazsın.

### Kendi sayfamızı yayınlamak

```bash
docker cp index.html web:/usr/share/nginx/html/index.html
curl -s localhost:8080 | grep "<h1>"
```

| Parça | Anlamı |
|---|---|
| `docker cp` | Makinenle container arasında dosya kopyalar |
| `index.html` | Kaynak: bizim dosyamız |
| `web:` | Hedef container |
| `/usr/share/nginx/html/` | nginx'in sayfaları okuduğu klasör |

Tarayıcıyı yenile, artık bizim sayfamız geliyor.

> ⚠️ Bu değişiklik **kalıcı değil**. Dosya container'ın yazılabilir katmanında durur, container'ı silersen sayfa da gider. Kalıcı yapmanın yolu volume'dur (Bölüm 4).

### İkinci container ve port çakışması

```bash
docker run -d -p 8081:80 --name web2 nginx
docker ps --format "table {{.Names}}\t{{.Ports}}"
docker run -d -p 8080:80 --name web3 nginx     # bilerek hata
```

Son komut şu hatayı verir:

```
Bind for 0.0.0.0:8080 failed: port is already allocated
```

İki container da içeride 80'i dinler, bu sorun değil. Çakışan şey **senin makinendeki 8080 portu**. Bir host portu aynı anda tek bir container'a verilebilir.

## 3. Container yaşam döngüsü

```bash
docker stop web       # durdurur, silmez
docker ps             # sadece çalışanlar: web görünmez
docker ps -a          # hepsi: web "Exited", web3 "Created"
docker start web      # aynen geri gelir
docker rm -f web web2 web3
```

```
created ──run──▶ running ──stop──▶ exited ──rm──▶ removed
                    ▲                 │
                    └──── start ──────┘
```

- `web3` hiç başlayamadı, çünkü portu çakıştı. Bu yüzden **Created** durumunda kaldı.
- `hello-world` container'ına isim vermediğimiz için Docker rastgele bir isim uydurdu. Gerçek işte her zaman `--name` kullan.
- `docker run --rm ...` komutu, container iş bitince kendini silsin diye kullanılır.
- `docker container prune` tüm durmuş container'ları temizler. Dikkat: senin diğer durmuş container'larını da siler.

## 4. Image'lar ve katmanlar

```bash
docker images
docker history nginx --format "{{.Size}}\t{{.CreatedBy}}" | cut -c1-70 | head -8
docker pull python:3.12-slim
```

- **Image** salt okunur bir tariftir. **Container** o tariften çalışan bir kopyadır.
- Image katmanlardan oluşur: en altta işletim sistemi katmanı, üstünde paketler, config dosyaları ve başlangıç komutu.
- Container başlarken bu katmanların üstüne bir **yazılabilir katman** eklenir. `docker cp` ile kopyaladığımız dosya bu katmana yazılır.
- Aynı temel katmanı kullanan image'lar o katmanı paylaşır, diskte iki kez yer kaplamaz.

## Ödev

`httpd` (Apache) image'ını **9090** portunda çalıştır. Tarayıcıda `localhost:9090` adresini aç, **"It works!"** yazısını gör. Sonra `docker ps` çıktısını videonun yorumlarına yapıştır.

<details>
<summary>İpucu</summary>

Apache container'ın içinde 80 portunu dinler. Yani `-p 9090:??`

</details>

## Temizlik

```bash
./temizlik.sh
```
