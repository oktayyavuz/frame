#!/usr/bin/env bash
# Frame'i yalnız bu kullanıcıya kurar. Yönetici yetkisi istemez.
#   ./kur.sh                kur
#   ./kur.sh --varsayilan   kur ve resimleri bundan sonra Frame ile aç (kaldırınca eskisine döner)
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
KIMLIK=io.github.oktayyavuz.frame
VERI="${XDG_DATA_HOME:-$HOME/.local/share}"; DURUM="${XDG_STATE_HOME:-$HOME/.local/state}/frame"; KOMUT="$HOME/.local/bin"
VARSAYILAN=0
for a in "$@"; do
  case "$a" in
    --varsayilan) VARSAYILAN=1 ;;
    -h|--yardim|--help) sed -n '2,4p' "$0" | cut -c3-; exit 0 ;;
    *) echo "Bilinmeyen seçenek: $a" >&2; exit 2 ;;
  esac
done
eksik=()
[ -x hazir/frame ] || command -v cargo >/dev/null || eksik+=("cargo (Rust)")
command -v magick >/dev/null || eksik+=("imagemagick 7")
QML="$(qtpaths6 --query QT_INSTALL_QML 2>/dev/null || echo /usr/lib/qt6/qml)"
for m in org/kde/kirigami QtQuick/Dialogs; do [ -d "$QML/$m" ] || eksik+=("$m"); done
if [ ${#eksik[@]} -gt 0 ]; then echo "Kurulamadı, şunlar eksik:" >&2; printf '  - %s\n' "${eksik[@]}" >&2; exit 1; fi

if [ -x hazir/frame ]; then IKILI=hazir/frame; else
  # Derleme proje klasörünün dışında yapılır.
  D="${FRAME_DERLEME:-}"
  if [ -z "$D" ]; then mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}"; D="$(mktemp -d "${XDG_CACHE_HOME:-$HOME/.cache}/frame-derleme.XXXXXX")"; trap 'rm -rf "$D"' EXIT; fi
  echo "Derleniyor, bir iki dakika sürebilir..."
  CARGO_TARGET_DIR="$D" cargo build --release --locked --quiet
  IKILI="$D/release/frame"
fi
mkdir -p "$KOMUT" "$VERI/applications" "$VERI/icons/hicolor/512x512/apps" "$DURUM"
install -m755 "$IKILI" "$KOMUT/frame"
install -m644 simge/frame.png "$VERI/icons/hicolor/512x512/apps/frame-resim.png"
TURLER="image/png image/jpeg image/webp image/gif image/svg+xml image/svg+xml-compressed image/avif image/heif image/jxl image/bmp image/tiff image/x-tga image/qoi"
cat > "$VERI/applications/$KIMLIK.desktop" <<D
[Desktop Entry]
Type=Application
Name=Frame
GenericName=Resim görüntüleyici
Comment=Resimleri aç, kırp, boyutlandır, WebP'ye çevir, karşılaştır
Exec=$KOMUT/frame %u
Icon=frame-resim
Terminal=false
Categories=Graphics;Viewer;Qt;KDE;
Keywords=resim;fotoğraf;görsel;kırp;webp;svg;image;viewer;
MimeType=${TURLER// /;};
D
kbuildsycoca6 >/dev/null 2>&1 || true
dbus-send --session --type=signal /KIconLoader org.kde.KIconLoader.iconChanged int32:0 2>/dev/null || true
echo "Frame kuruldu."
if [ $VARSAYILAN = 1 ]; then
  for t in $TURLER; do
    E="$(xdg-mime query default "$t" 2>/dev/null)"
    [ "$E" = "$KIMLIK.desktop" ] || { [ -f "$DURUM/onceki" ] && sed -i "\\#^$t #d" "$DURUM/onceki"; echo "$t $E" >> "$DURUM/onceki"; }
    xdg-mime default "$KIMLIK.desktop" "$t" 2>/dev/null
  done
  echo "Resimler artık Frame ile açılıyor."
else echo "Resimleri hep bununla açmak için: ./kur.sh --varsayilan"; fi
