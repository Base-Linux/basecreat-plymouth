# Özel Plymouth Açılış Teması (Custom Plymouth Boot Theme)

501 kareden (1920x1080 RGBA PNG) oluşturulmuş eksiksiz bir Plymouth açılış animasyonu teması.

## Tema Detayları

- **Kare Sayısı**: 501 (0000.png - 0500.png)
- **Çözünürlük**: 1920 × 1080
- **Format**: PNG, 8-bit RGBA
- **Kare Hızı (FPS)**: ~30 FPS
- **Süre**: ~16.7 saniye (son karede döngüye girer)
- **Arka Plan**: Siyah (0, 0, 0)

## Dosyalar

```
├── 0000.png - 0500.png    # Animasyon kareleri (toplam 501 adet)
├── custom-theme.plymouth   # Tema yapılandırma dosyası
├── custom-theme.script     # Animasyon mantığı (JavaScript benzeri)
├── install.sh              # Kurulum betiği (sudo ile çalıştırın)
├── uninstall.sh            # Kaldırma betiği (sudo ile çalıştırın)
├── preview.sh              # Kurulum yapmadan önizleme
└── README.md               # Bu dosya
```

## Hızlı Başlangıç

### Önizleme (kurulum yapmadan)
```bash
./preview.sh
```
`plymouth-preview` (`plymouth-x11` paketinden gelir) veya `plymouthd` gerektirir.

### Kurulum
```bash
sudo ./install.sh
```
Bu komut şunları yapar:
1. Tüm kareleri ve tema dosyalarını `/usr/share/plymouth/themes/custom-theme/` dizinine kopyalar
2. Temayı Plymouth'a kaydeder
3. Varsayılan açılış teması olarak ayarlar
4. initramfs'i yeniden oluşturur

### Kaldırma
```bash
sudo ./uninstall.sh
```
Temayı kaldırır ve varsayılan bir temaya (bgrt veya spinner) geri döner.

## Manuel Kurulum

Manuel kurulumu tercih ederseniz:

```bash
# Tema dizinini oluşturun
sudo mkdir -p /usr/share/plymouth/themes/custom-theme

# Kareleri kopyalayın
sudo cp *.png /usr/share/plymouth/themes/custom-theme/

# Tema dosyalarını kopyalayın
sudo cp custom-theme.plymouth custom-theme.script /usr/share/plymouth/themes/custom-theme/

# İzinleri ayarlayın
sudo chmod 644 /usr/share/plymouth/themes/custom-theme/*

# Kaydedin ve etkinleştirin
sudo plymouth-set-default-theme -R custom-theme
```

## Temayı Test Etme

### plymouth-preview kullanarak (önerilen)
```bash
sudo plymouth-preview --theme-dir=/usr/share/plymouth/themes/custom-theme --theme=custom-theme
```

### Doğrudan plymouthd kullanarak
```bash
# Terminal 1: Arka plan hizmetini (daemon) başlatın
sudo plymouthd --debug --debug-file=/dev/stdout

# Terminal 2: Açılış ekranını gösterin
sudo plymouth --show-splash

# Animasyonu görmek için bekleyin, ardından çıkın
sudo plymouth quit
```

### initramfs içinde test etme (gerçek açılışta)
```bash
# Kurulumdan sonra initramfs'i güncelleyin
sudo update-initramfs -u

# Ardından açılışta görmek için sistemi yeniden başlatın
```

## Özelleştirme

### Kare Hızını (FPS) Değiştirme
`custom-theme.script` dosyasını düzenleyin:
```javascript
frame_duration = 0.03333  // ~30 FPS (1/30)
# 60 FPS için: frame_duration = 0.01666
# 24 FPS için: frame_duration = 0.04166
```

### Arka Plan Rengini Değiştirme
`custom-theme.script` dosyasını düzenleyin:
```javascript
Window.SetBackgroundTopColor(0.0, 0.0, 0.0)    // Siyah
Window.SetBackgroundBottomColor(0.0, 0.0, 0.0) // Siyah
# Koyu mavi için: (0.0, 0.0, 0.1)
# Gradyan (renk geçişi) için: farklı üst/alt renkler kullanın
```

### Açılış İlerleme Çubuğu Ekleme
`custom-theme.script` dosyasındaki `progress_callback` fonksiyonunun yorum satırlarını kaldırın ve düzenleyin.

### Metin Mesajları Ekleme
`message_callback` fonksiyonunu düzenleyin ve bir yazı tipi (font) ekleyin:
```javascript
message_font = Font("DejaVuSans.ttf", 24)
# Tema dizininde yazı tipi dosyasının bulunmasını gerektirir
```

## Sorun Giderme

### Tema açılışta görünmüyor
1. initramfs'in güncellendiğinden emin olun: `sudo update-initramfs -u`
2. Temanın ayarlandığını kontrol edin: `plymouth-set-default-theme`
3. Dosyaların mevcut olduğunu doğrulayın: `ls -la /usr/share/plymouth/themes/custom-theme/`

### Animasyon çok hızlı veya çok yavaş
`custom-theme.script` dosyasındaki `frame_duration` değerini ayarlayın.

### Bellek sorunları (çok fazla kare)
Betik, 10 karelik önbellek ile isteğe bağlı yükleme (on-demand loading) kullanır. Gerekirse `max_cache_size` değerini artırın veya daha az bellek kullanımı için azaltın.

### Kareler ortalanmamış
Betik her kareyi otomatik olarak ortalar. Hizalama bozuksa kare boyutlarının tutarlı olup olmadığını kontrol edin.

### Siyah ekran / animasyon yok
1. Plymouth'un kurulu olduğunu kontrol edin: `which plymouthd`
2. Çekirdek (kernel) komut satırında `splash` parametresinin bulunduğunu doğrulayın
3. initramfs'in Plymouth'u içerdiğini kontrol edin: `lsinitramfs /boot/initrd.img-$(uname -r) | grep plymouth`

## Tema Yapısı Referansı

### custom-theme.plymouth
```ini
[Plymouth Theme]
Name=Custom Animation
Description=A custom boot animation theme
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/custom-theme
ScriptFile=/usr/share/plymouth/themes/custom-theme/custom-theme.script
```

### Temel Plymouth Betik Fonksiyonları
- `Plymouth.SetRefreshFunction(func)` - Her karede çağrılır
- `Plymouth.SetBootProgressFunction(func)` - Açılış ilerlemesi (0.0-1.0)
- `Plymouth.SetMessageFunction(func)` - Metin mesajları
- `Plymouth.SetStatusFunction(func)` - Durum değişiklikleri
- `Plymouth.SetQuitFunction(func)` - Açılış tamamlandığında çağrılır

### Sprite Yöntemleri
- `sprite.SetImage(image)` - Sprite görselini ayarlar
- `sprite.SetX(x)`, `sprite.SetY(y)` - Konumu ayarlar
- `sprite.SetZOrder(z)` - Katman sırasını ayarlar

## Lisans

Kareler: Kendi çiziminiz / tasarımınız
Tema betikleri: MIT Lisansı - değiştirmekte ve dağıtmakta özgürsünüz
