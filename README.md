# basecreat Plymouth Teması

BaseOS için hazırlanmış Plymouth önyükleme animasyonu teması.

Blender ile render edilmiş 136 kareden oluşan animasyonda önce baseOS logosunu oluşturan parçalar dairesel bir hareketle bir araya gelir, ardından **baseOS** yazısı aşağıdan yukarı kayarak logonun yanına yerleşir ve son karede sabit kalır.

## 📦 Özellikler

| Özellik | Değer |
|---------|-------|
| **Tema Adı** | basecreat |
| **Kare Sayısı** | 136 kare (`0000.png` – `0135.png`) |
| **Çözünürlük** | 1920×1013 (kaynak: 2048×1080) |
| **Renk Formatı** | 16 renkli palet PNG (PNG8) |
| **Kare Hızı** | ~24 FPS (~5.7 saniye) |
| **Arka Plan** | `#949494` (karelerin arka planıyla aynı gri) |
| **Boyut (kurulu)** | ~1.7 MB |
| **Kaynak Boyutu** | 9.9 MB (136 JPG) |

## 🚀 Kurulum

### Otomatik Kurulum (Önerilen)

```bash
# Depoyu klonlayın
git clone https://github.com/Base-Linux/basecreat-plymouth.git
cd basecreat-plymouth

# Temayı yükleyin (root yetkisi gerektirir)
sudo ./install.sh
```

### Manuel Kurulum

```bash
# Tema dizinini oluşturun
sudo mkdir -p /usr/share/plymouth/themes/basecreat

# Kareleri ve yapılandırma dosyalarını kopyalayın
sudo cp optimized/*.png /usr/share/plymouth/themes/basecreat/
sudo cp basecreat.plymouth basecreat.script /usr/share/plymouth/themes/basecreat/

# İzinleri ayarlayın
sudo chmod 644 /usr/share/plymouth/themes/basecreat/*

# Temayı etkinleştirin (initramfs'i de günceller)
sudo plymouth-set-default-theme -R basecreat

# Gerekirse initramfs'i elle güncelleyin
sudo update-initramfs -u  # Debian/Ubuntu
sudo dracut --force       # Fedora/RHEL
sudo mkinitcpio -P        # Arch Linux
```

## 🔍 Önizleme

Yeniden başlatmadan test etmek için:

```bash
# Yöntem 1: kolay yol
./preview.sh

# Yöntem 2: plymouth-preview (plymouth-x11 paketi gerektirir)
sudo plymouth-preview --theme-dir=/usr/share/plymouth/themes/basecreat --theme=basecreat

# Yöntem 3: plymouthd ile (iki terminal)
# Terminal 1:
sudo plymouthd --debug --debug-file=/dev/stdout --theme=basecreat --theme-dir=/usr/share/plymouth/themes/basecreat

# Terminal 2:
sudo plymouth --show-splash
# Animasyonu gördükten sonra:
sudo plymouth quit
```

## 🗑️ Kaldırma

```bash
sudo ./uninstall.sh
```

Veya manuel:

```bash
sudo plymouth-set-default-theme -R bgrt  # veya spinner
sudo rm -rf /usr/share/plymouth/themes/basecreat
sudo update-initramfs -u
```

## ⚙️ Özelleştirme

### Kare Hızı Değiştirme

`basecreat.script` dosyasında:

```javascript
frame_duration = 0.041666  // ~24 FPS
// 30 FPS için: 0.033333
// 60 FPS için: 0.016666
```

### Arka Plan Rengi

`basecreat.script` dosyasında (`#949494` = 148,148,148):

```javascript
Window.SetBackgroundTopColor(0.580392, 0.580392, 0.580392)
Window.SetBackgroundBottomColor(0.580392, 0.580392, 0.580392)
```

### Kendi Karelerinizi Kullanma

1. Karelerinizi `optimized/` dizinine `0000.png`, `0001.png`, ... formatında yerleştirin
2. Toplam kare sayısını `basecreat.script` içindeki `frame_count = 136` değerini güncelleyin
3. Arka plan rengini karelerinizin kenar rengine göre ayarlayın
4. `sudo ./install.sh` ile yeniden kurun

### Kaynak JPG'lerden Yeniden Optimize Etme

```bash
mkdir -p optimized
for f in Other/*.jpg; do
    base=$(basename "$f" .jpg)
    convert "$f" -resize "1920x1013!" -strip -colors 16 -depth 8 \
        -define png:compression-level=9 -define png:compression-strategy=1 \
        PNG8:"optimized/${base}.png"
done
```

## 📁 Dosya Yapısı

```
basecreat-plymouth/
├── optimized/
│   └── 0000.png - 0135.png    # 136 optimize edilmiş kare (~1.7 MB)
├── basecreat.plymouth          # Tema meta verisi
├── basecreat.script            # Animasyon mantığı (Plymouth script)
├── install.sh                  # Kurulum betiği
├── uninstall.sh                # Kaldırma betiği
├── preview.sh                  # Önizleme betiği
├── LICENSE                     # GPL-3.0 lisansı
└── README.md                   # Bu dosya
```

## 🛠️ Optimizasyon Detayları

Kaynak kareler Blender'dan **2048×1080 JPG (9.9 MB)** olarak geldi. Plymouth teması için şu optimizasyonlar uygulandı:

1. **Çözünürlük**: 2048×1080 → 1920×1013 (en-boy oranı korunarak 1080p ekrana sığacak şekilde)
2. **Renk**: 24-bit JPG → 16 renkli paletli PNG8 (görsel olarak kayıpsıza yakın, 4-bit indeksli)
3. **Sıkıştırma**: PNG sıkıştırma seviyesi 9 (en yüksek kayıpsız sıkıştırma)
4. **Sonuç**: 9.9 MB → **~1.7 MB** (%83 azalma)

Karelerin arka planı düz gri (`#949494`) olduğundan Plymouth pencere arka planı da aynı renge ayarlandı; böylece farklı ekran çözünürlüklerinde kenarlarda siyah bant oluşmaz.

## 📋 Gereksinimler

- `plymouth` (sistemde kurulu olmalı)
- `plymouth-x11` (önizleme için `plymouth-preview` komutu)
- `imagemagick` (kareleri yeniden optimize etmek için)

## 📄 Lisans

GPL-3.0 — ayrıntılar için [LICENSE](LICENSE) dosyasına bakın.

## 🤝 Katkı

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/yeni-ozellik`)
3. Değişikliklerinizi commit edin (`git commit -am 'Yeni özellik eklendi'`)
4. Branch'inizi pushlayın (`git push origin feature/yeni-ozellik`)
5. Pull Request açın

## 📞 Destek

- **Sorun bildirimi**: [GitHub Issues](https://github.com/Base-Linux/basecreat-plymouth/issues)
- **Base Linux**: [base-linux.org](https://base-linux.org)