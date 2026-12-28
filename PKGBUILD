# Maintainer: Base Linux <https://github.com/Base-Linux>
pkgname=basecreat-plymouth
pkgver=1.0.0
pkgrel=1
pkgdesc="BaseOS logo animation theme for Plymouth"
arch=('any')
url="https://github.com/Base-Linux/basecreat-plymouth"
license=('GPL-3.0-only')
depends=('plymouth')
install="$pkgname.install"
source=("$pkgname-$pkgver.tar.gz::https://github.com/Base-Linux/basecreat-plymouth/archive/refs/tags/v$pkgver.tar.gz")
sha256sums=('f185311e0161b5b86f4ba515dd4565deb118710c4cc2a726cebbe1232aacd832')

package() {
  local theme_dir="$pkgdir/usr/share/plymouth/themes/basecreat"

  install -dm755 "$theme_dir"
  install -m644 "$srcdir/$pkgname-$pkgver/basecreat.plymouth" "$theme_dir/basecreat.plymouth"
  install -m644 "$srcdir/$pkgname-$pkgver/basecreat.script" "$theme_dir/basecreat.script"
  install -m644 "$srcdir/$pkgname-$pkgver/frames/"*.png "$theme_dir/"
}
