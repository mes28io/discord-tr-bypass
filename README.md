# Discord TR Bypass (macOS)

VPN kullanmadan Discord'a girmek için. **Ping'ini etkilemez:** sadece Discord'un trafiği bilgisayarındaki küçük bir yerel proxy'den ([SpoofDPI](https://github.com/xvzc/SpoofDPI)) geçer. Oyunlar ve diğer her şey normal internetinden gider. Uzak sunucu yok, VPN yok.

## Kurulum

[Homebrew](https://brew.sh) kurulu olmalı. Terminal'i aç ve şunu yapıştır:

```bash
git clone https://github.com/mes28io/discord-tr-bypass.git && cd discord-tr-bypass && ./install.sh
```

Kurulum şunları yapar:
1. SpoofDPI'yi kurar (ilk seferde birkaç dakika sürebilir).
2. **Senin internetinde** hangi engel aşma yönteminin çalıştığını test eder ve onu seçer. Operatörler farklı olduğu için bu adım önemli.
3. Discord kurulu değilse proxy üzerinden indirip kurar.
4. İki arka plan yardımcısı kurar, ikisi de oturum açınca kendiliğinden başlar:
   - **Proxy:** sadece Discord'un kullandığı yerel proxy.
   - **Watcher:** Discord proxy'siz açılırsa (Dock ikonu, Spotlight, güncelleme sonrası yeniden başlama) onu kapatıp proxy ile yeniden açar.

Bundan sonra **Discord'u normal şekilde aç**, hangi ikondan açtığın fark etmez. Bir an "Update failed" yazısı görürsen bekle, kendini proxy ile yeniden başlatır.

macOS "Arka plan öğeleri eklendi" bildirimi gösterebilir. **İzin verili bırak**, yoksa otomatik kısım çalışmaz.

## Ping zıplıyorsa (isteğe bağlı)

Wi-Fi'de oyun ping'in arada bir zıplıyorsa (örneğin 15 ms'den 300 ms'ye) sebebi büyük ihtimalle macOS'un AirDrop/Handoff için kullandığı **AWDL** arayüzü. Bu düzeltme AWDL'yi kapalı tutar:

```bash
sudo ./ping-fix/install.sh
```

AirDrop lazım olunca Uygulamalar'daki **AirDrop Aç** uygulamasına tıkla. AirDrop 10 dakika açık kalır, sonra kendiliğinden kapanır.

## Kaldırma

```bash
./uninstall.sh
```

```bash
sudo ./ping-fix/uninstall.sh
```

## Sorun giderme

- **Discord açılmıyor / sürekli "Update failed":** Kurulumu tekrar çalıştır (`./install.sh`). Operatör yöntem değiştirmiş olabilir; kurulum yöntemleri yeniden test eder.
- **Proxy logu:** `~/Library/Logs/spoofdpi-discord.log`
- **Sesli kanal bağlanmıyor:** Ses UDP kullanır ve proxy'den geçmez. Genelde engelli değildir, ama sorun olursa issue aç.

---

*English:* macOS installer that routes only Discord through a local SpoofDPI proxy to get past DPI/DNS blocking in Turkey, without a VPN and without affecting game latency. Run `./install.sh`; it auto-detects a working bypass method for your ISP.
