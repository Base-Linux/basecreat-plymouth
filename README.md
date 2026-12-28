# basecreat Plymouth Teması

BaseOS için hazırlanmış Plymouth önyükleme animasyonu teması.

Blender ile render edilmiş 136 kareden oluşan animasyonda önce baseOS logosunu oluşturan parçalar dairesel bir hareketle bir araya gelir, ardından **baseOS** yazısı aşağıdan yukarı kayarak logonun yanına yerleşir ve son karede sabit kalır.

## 📦 Özellikler

| Özellik | Değer |
|---------|-------|
| **Tema Adı** | basecreat |
| **Paket Adı** | basecreat-plymouth |
| **Kare Sayısı** | 136 kare (`0000.png` – `0135.png`) |
| **Çözünürlük** | 2048×1080 (kaynakla aynı, yeniden boyutlandırma yok) |
| **Renk Formatı** | 16 renkli palet PNG (PNG8) |
| **Kare Hızı** | ~24 FPS (~5.7 saniye) |
| **Arka Plan** | `#949494` (karelerin arka planıyla aynı gri) |
| **Boyut (kurulu)** | ~1.8 MB |
| **Kaynak Boyutu** | 9.9 MB (136 JPG) |

> **Not:** Plymouth yalnızca PNG ve BMP yükleyebilir (JPG desteklemez). Bu yüzden `Other/` klasöründeki kaynak JPG kareler, çözünürlük düşürülmeden ve görsel kayıp olmadan PNG8'e dönüştürülmüştür. Dönüşüm sonrası boyut zaten 9.9 MB'tan ~1.8 MB'a düşmektedir.

## 📦 Arch Linux Paketi (PKGBUILD)

Depo kökünde bir `PKGBUILD` bulunur:

```bash
# Paketi derle (kurulum yapmaz)
makepkg

# Derle ve kur (kurulumdan sonra etkinleştirmeyi unutmayın)
makepkg -si
```

Derleme sonucu: `basecreat-plymouth-1.0.0-1-any.pkg.tar.zst`

Kurulumdan sonra temayı etkinleştirmek için:

```bash
sudo plymouth-set-default-theme -R basecreat
```

Kaldırmak için:

```bash
sudo pacman -Rns basecreat-plymouth
```

## 🚀 Kurulum (Betik ile)

```bash
git clone https://github.com/Base-Linux/basecreat-plymouth.git
cd basecreat-plymouth

# Temayı yükleyin (root yetkisi gerektirir, initramfs'i de günceller)
sudo ./install.sh
```

### Manuel Kurulum

```bash
# Tema dizinini oluşturun
sudo mkdir -p /usr/share/plymouth/themes/basecreat

# Kareleri ve yapılandırma dosyalarını kopyalayın
sudo cp frames/*.png /usr/share/plymouth/themes/basecreat/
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

### Kaynak JPG'lerden PNG Kareleri Yeniden Oluşturma

```bash
mkdir -p frames
for f in Other/*.jpg; do
    base=$(basename "$f" .jpg)
    convert "$f" -strip -colors 16 \
        -define png:compression-level=9 -define png:compression-strategy=1 \
        PNG8:"frames/${base}.png"
done
```

### Yeni Kareler Ekleme

1. Kareleri `frames/` dizinine `0000.png`, `0001.png`, ... formatında yerleştirin
2. Toplam kare sayısını `basecreat.script` içindeki `frame_count = 136` değerini güncelleyin
3. Arka plan rengini karelerinizin kenar rengine göre ayarlayın
4. Yeni bir sürüm etiketi için `pkgver` değerini artırıp değişiklikleri pushlayın, ardından `v$pkgver` etiketi oluşturup pushlayın

## 📁 Dosya Yapısı

```
basecreat-plymouth/
├── frames/
│   └── 0000.png - 0135.png     # 136 kare (2048×1080, PNG8, ~1.8 MB)
├── basecreat.plymouth           # Tema meta verisi
├── basecreat.script             # Animasyon mantığı (Plymouth script)
├── PKGBUILD                     # Arch Linux paket derleme betiği
├── basecreat-plymouth.install   # Paket kurulum/kaldırma mesajları
├── install.sh                   # Kurulum betiği
├── uninstall.sh                 # Kaldırma betiği
├── preview.sh                   # Önizleme betiği
├── LICENSE                      # GPL-3.0 lisansı
└── README.md                    # Bu dosya
```

## 🛠️ Notlar

- Karelerin arka planı düz gri (`#949494`) olduğundan Plymouth pencere arka planı da aynı renge ayarlandı; böylece farklı ekran çözünürlüklerinde kenarlarda siyah bant oluşmaz.
- Kareler isteğe bağlı olarak (talep üzerine) yüklenir ve yalnızca son 10 kare bellekte tutulur (`max_cache_size`).
- Animasyon son karede (logo + baseOS yazısı) sabit kalır.

## 📋 Gereksinimler

- `plymouth` (sistemde kurulu olmalı)
- `plymouth-x11` (önizleme için `plymouth-preview` komutu)
- `imagemagick` (kaynak JPG'leri PNG'ye dönüştürmek için)
- `base-devel` (PKGBUILD derlemek için)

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