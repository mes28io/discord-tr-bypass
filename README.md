# Discord TR Bypass (Mac)

VPN olmadan Discord'a girmek için. **Ping'ini etkilemez:** sadece Discord, bilgisayarındaki küçük bir yerel proxy'den ([SpoofDPI](https://github.com/xvzc/SpoofDPI)) geçer. Oyunlar ve diğer her şey normal internetinden gider. Uzak sunucu yok, VPN yok.

## Kurulum (tek adım)

1. **Terminal'i aç:** klavyede `⌘ Command + Boşluk`'a bas, `Terminal` yaz, Enter'a bas.
2. Aşağıdaki satırın tamamını kopyala, Terminal'e yapıştır (`⌘ Command + V`) ve **Enter**'a bas:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/mes28io/discord-tr-bypass/main/install.sh)"
```

3. Ekrandaki yönergeleri takip et ve bitene kadar Terminal'i kapatma.

**Kurulum sırasında bilmen gerekenler:**
- **Mac şifreni isteyebilir.** Yazarken ekranda hiçbir şey görünmez, bu normal. Yazıp Enter'a bas.
- Mac'inde Homebrew yoksa önce onu kurar. "Press RETURN" derse Enter'a bas. Apple "Komut Satırı Araçları" penceresi açarsa **Yükle**'ye bas.
- İlk kurulum **10-20 dakika** sürebilir, takıldı sanma.
- Sonunda ping düzeltmesi isteyip istemediğini sorar (aşağıda anlatıldı). `e` ya da `h` yazıp Enter'a bas.

Bitince **Discord'u normal şekilde aç**, hangi ikondan açtığın fark etmez. Bir an "Update failed" yazısı görürsen bekle, kendini düzeltip açılır.

macOS "Arka plan öğeleri eklendi" bildirimi gösterirse **izin verili bırak**, yoksa otomatik kısım çalışmaz.

## Ne yapıyor?

1. Gerekirse Homebrew'u kurar (Mac için standart program yükleyicisi).
2. SpoofDPI'yi kurar.
3. **Senin internetinde** hangi engel aşma yönteminin çalıştığını test eder ve onu seçer (her operatör farklı).
4. Discord kurulu değilse indirip kurar.
5. Mac açılınca kendiliğinden başlayan iki küçük yardımcı kurar:
   - **Proxy:** sadece Discord'un kullandığı yerel proxy.
   - **Otomatik düzeltici:** Discord proxy'siz açılırsa onu kapatıp proxy ile yeniden açar.

## Ping düzeltmesi (isteğe bağlı)

Wi-Fi'de oyunda ping arada bir zıplıyorsa (örneğin 15 ms'den 300 ms'ye) sebep büyük ihtimalle macOS'un AirDrop/Handoff için kullandığı **AWDL** özelliği. Bu düzeltme AWDL'yi kapalı tutar. Kurulumun sonunda `e` dersen kurulur.

Sonradan kurmak istersen:

```bash
sudo bash -c "$(curl -fsSL https://raw.githubusercontent.com/mes28io/discord-tr-bypass/main/ping-fix/install.sh)"
```

AirDrop lazım olunca Uygulamalar'daki **AirDrop Aç** uygulamasına tıkla. 10 dakika açık kalır, sonra kendiliğinden kapanır.

## Kaldırma

```bash
"$HOME/Library/Application Support/discord-bypass/uninstall.sh"
```

Ping düzeltmesini kaldırmak için:

```bash
sudo bash -c "$(curl -fsSL https://raw.githubusercontent.com/mes28io/discord-tr-bypass/main/ping-fix/uninstall.sh)"
```

## Sorun giderme

- **Discord açılmıyor / sürekli "Update failed":** Kurulum komutunu tekrar çalıştır. Operatör yöntem değiştirmiş olabilir; kurulum yöntemleri yeniden test eder.
- **"Hiçbir yöntem Discord'a ulaşamadı":** Ekranın görüntüsünü alıp kurulumu sana göndereni haberdar et ya da bir issue aç.
- **Proxy logu:** `~/Library/Logs/spoofdpi-discord.log`

---

*English:* macOS installer that routes only Discord through a local SpoofDPI proxy to get past DPI/DNS blocking in Turkey, without a VPN and without affecting game latency. Installs Homebrew if needed and auto-detects a working bypass method for the ISP. One-liner: `bash -c "$(curl -fsSL https://raw.githubusercontent.com/mes28io/discord-tr-bypass/main/install.sh)"`
