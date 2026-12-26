olc() { magick identify -format "%m %wx%h" "$1" 2>/dev/null; }
ac() { "$FRAME" "$1" >>"$C/frame.log" 2>&1 & P=$!; sleep 1.3; }
renk() { magick "$C/$1.png" -format "%[hex:p{$2}]" info: | cut -c1-6; }
ac "$G/r/resim1.png"; cek ilk
tus sag; sleep .5; cek ikinci
tus sol sol; sleep .8; cek vektor
tus sag; sleep .4
cek svgden-sonra; esit "vektörden sonraki resim görünür" evet "$([ "$(renk svgden-sonra 960,500)" != 121418 ] && echo evet)"
tus c; sleep .6; cek kirp-once
fare 420 300 :60; tus ctrl+s; sleep 1.2; esit "dokunmadan kırpınca tam boy" "WEBP 1600x900" "$(olc "$G/r/resim1.webp")"; cek kaydedildi
tus esc esc; sleep .3; tus r e; sleep .3; tus enter; sleep 1.5; esit "döndürülmüş hâli kaydedilir" "WEBP 900x1600" "$(olc "$G/r/resim1 (2).webp")"
tus e; sleep .2; tus k; sleep .8; cek karsi; tus esc
tus ctrl+c; sleep 1; "$DENE" oku image/png > "$C/pano.png" 2>/dev/null; esit "kopyalanan resim" "PNG 900x1600" "$(olc "$C/pano.png")"
tus sil; sleep .8; esit "Delete çöpe atar" "yok 1" "$([ -e "$G/r/resim1.png" ] || echo yok) $(find "$G/data/Trash/files" -name 'resim1.png' 2>/dev/null | wc -l)"
tus esc; sleep .4; esit "Esc kapatır" kapali "$(kill -0 $P 2>/dev/null || echo kapali)"
"$FRAME" >>"$C/frame.log" 2>&1 & P=$!; sleep 1; cek bos; kill $P
esit "arayüzde hata yok" "" "$(grep -E 'TypeError|ReferenceError|Error:|is not (defined|a function|a type)|loop|Unable' "$C/frame.log" | sort -u | head -5)"
