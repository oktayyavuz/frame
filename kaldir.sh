#!/usr/bin/env bash
# Frame'i kaldırır, resimleri önceki programa geri bağlar. Resimlerine dokunmaz.
set -euo pipefail
KIMLIK=io.github.oktayyavuz.frame
VERI="${XDG_DATA_HOME:-$HOME/.local/share}"; DURUM="${XDG_STATE_HOME:-$HOME/.local/state}/frame"
if [ -f "$DURUM/onceki" ]; then
  while read -r t e; do [ "$(xdg-mime query default "$t" 2>/dev/null)" = "$KIMLIK.desktop" ] && [ -n "$e" ] && xdg-mime default "$e" "$t" 2>/dev/null; done < "$DURUM/onceki"
fi
rm -f "$HOME/.local/bin/frame" "$VERI/applications/$KIMLIK.desktop" "$VERI/icons/hicolor/512x512/apps/frame-resim.png" "$DURUM/onceki"
rmdir "$DURUM" 2>/dev/null || true
kbuildsycoca6 >/dev/null 2>&1 || true
echo "Frame kaldırıldı."
