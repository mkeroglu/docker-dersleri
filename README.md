# Sıfırdan Docker

"Sıfırdan Docker" YouTube serisinin kod ve komut deposu. Videolarda gördüğün her komut, gerçek bir Linux sunucuda (Fedora, Docker 29) çalıştırıldı. Çıktılar videodakilerle aynı.

```bash
git clone https://github.com/mkeroglu/docker-dersleri.git
cd docker-dersleri
```

| Bölüm | Konu | Klasör |
|---|---|---|
| 1 | Docker nedir? İlk container'lar, portlar, image katmanları | [bolum-1-ilk-container](bolum-1-ilk-container) |
| 2 | Dockerfile: 1.65 GB'lık image'ı 196 MB'a indirmek | [bolum-2-dockerfile](bolum-2-dockerfile) |
| 3 | Hata ayıklama: kapanan, erişilemeyen, ölen container'lar | [bolum-3-hata-ayiklama](bolum-3-hata-ayiklama) |
| 4 | Volume, bind mount, network ve env | [bolum-4-volume-network-env](bolum-4-volume-network-env) |
| 5 | Docker Compose: uygulama + Redis tek dosyada | [bolum-5-compose](bolum-5-compose) |
| 6 | Registry: tag, push, pull ve `latest` tuzağı | [bolum-6-registry](bolum-6-registry) |

## Gereksinimler

- Docker Engine (Linux) veya Docker Desktop (Windows/macOS)
- `curl` ve `git`

Kurulumu kontrol et:

```bash
docker version
docker run hello-world
```

## Lisans

MIT
