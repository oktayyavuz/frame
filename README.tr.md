# Frame

KDE Plasma 6 için resim görüntüleyici. Açar; kırpar, boyutlandırır, WebP'ye çevirir, iki resmi yan yana koyar.

[English](README.md)

- Oklar klasördeki resimleri gezer, tekerlek imlecin altına yakınlaşır. SVG her yakınlıkta yeniden çizilir, bulanıklaşmaz.
- **Dışa aktar:** boy, biçim (PNG, JPG, WebP, AVIF) ve kalite. Kaydetmeden önce çıkacak dosyanın gerçek boyutunu gösterir. Özgün dosyaya dokunmaz, yanına yenisini kaydeder.
- **Karşılaştır:** iki resim aynı anda yakınlaşır ve kayar.

| Tuş | |
|---|---|
| Sol, Sağ | önceki, sonraki |
| Artı, Eksi, 0, 1 | yakınlaş, uzaklaş, sığdır, gerçek boy |
| C, R, M | kırp, döndür, aynala |
| K | karşılaştır |
| E, Ctrl+S | dışa aktar, kaydet |
| B | zemin: koyu, açık, kareli |
| Ctrl+C, Delete, F | kopyala, çöpe at, tam ekran |

## Kurulum

```bash
./kur.sh --varsayilan
```

`--varsayilan` resimleri Frame'e bağlar; `./kaldir.sh` eski programa geri verir. Rust, ImageMagick 7 ve Kirigami ister. AVIF, HEIC, JXL ve PSD için `kimageformats` gerekir.

## Testler

`cargo test -p frame-cekirdek` kırpma ve çevirmeyi gerçek dosyalarla dener. `testler/oturum.sh` programı görünmez bir KWin oturumunda kullanır; [Stash](https://github.com/oktayyavuz/stash)'teki `dene` yardımcısını ister.

## Lisans

[GPL-3.0](LICENSE)
