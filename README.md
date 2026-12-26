# Frame

An image viewer for KDE Plasma 6 that also crops, resizes, converts to WebP and puts two images side by side.

[Türkçe](README.tr.md)

- Arrows walk through the folder, the wheel zooms under the pointer. SVGs are redrawn at every zoom level, so they stay sharp.
- **Export:** size, format (PNG, JPG, WebP, AVIF) and quality. You see the real size of the resulting file before saving. The original is never touched; a new file is saved next to it.
- **Compare:** two images zoom and pan together.

| Key | |
|---|---|
| Left, Right | previous, next |
| Plus, Minus, 0, 1 | zoom in, zoom out, fit, actual size |
| C, R, M | crop, rotate, mirror |
| K | compare |
| E, Ctrl+S | export, save |
| B | backdrop: dark, light, checkered |
| Ctrl+C, Delete, F | copy, trash, full screen |

The interface is in Turkish.

## Install

```bash
./kur.sh --varsayilan
```

`--varsayilan` makes Frame the default for images; `./kaldir.sh` gives them back to the previous program. Needs Rust, ImageMagick 7 and Kirigami. AVIF, HEIC, JXL and PSD need `kimageformats`.

## Tests

`cargo test -p frame-cekirdek` crops and converts real files. `testler/oturum.sh` uses the program in an invisible KWin session; it needs the `dene` helper from [Stash](https://github.com/oktayyavuz/stash).

## License

[GPL-3.0](LICENSE)
