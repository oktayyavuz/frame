//! Frame çekirdeği: klasördeki resimler, dışa aktarma, çöp ve pano. Resim işlerini ImageMagick yapar.
use serde_json::{Value, json};
use std::{cmp::Ordering, fs, path::{Path, PathBuf}, process::{Command, Stdio}, sync::atomic::{AtomicU64, Ordering as Sira}, thread, time::UNIX_EPOCH};

pub const UZANTI: [&str; 21] = ["png", "jpg", "jpeg", "jfif", "webp", "gif", "svg", "svgz", "avif", "heic", "heif", "jxl", "bmp", "ico", "tif", "tiff", "tga", "qoi", "psd", "xcf", "exr"];

pub fn resim_mi(y: &Path) -> bool { y.extension().and_then(|u| u.to_str()).is_some_and(|u| UZANTI.contains(&u.to_lowercase().as_str())) }
/// "resim2" "resim10"dan önce gelir.
pub fn dogal(a: &str, b: &str) -> Ordering {
    let (a, b) = (a.to_lowercase(), b.to_lowercase());
    let (mut x, mut y) = (a.chars().peekable(), b.chars().peekable());
    loop {
        match (x.peek().copied(), y.peek().copied()) {
            (None, None) => return Ordering::Equal, (None, _) => return Ordering::Less, (_, None) => return Ordering::Greater,
            (Some(c), Some(d)) if c.is_ascii_digit() && d.is_ascii_digit() => {
                let say = |i: &mut std::iter::Peekable<std::str::Chars>| { let mut s = String::new(); while let Some(c) = i.next_if(|c| c.is_ascii_digit()) { s.push(c) } s.trim_start_matches('0').to_string() };
                let (m, n) = (say(&mut x), say(&mut y));
                match m.len().cmp(&n.len()).then(m.cmp(&n)) { Ordering::Equal => {} o => return o }
            }
            (Some(c), Some(d)) => { if c != d { return c.cmp(&d) } x.next(); y.next(); }
        }
    }
}
/// Dosyanın klasöründeki resimler ve dosyanın sırası. Klasör verilirse ilk resimden başlar.
pub fn liste(y: &Path) -> Value {
    let y = fs::canonicalize(y).unwrap_or_else(|_| y.to_path_buf());
    let d = if y.is_dir() { y.clone() } else { y.parent().map(Path::to_path_buf).unwrap_or_default() };
    let mut l: Vec<PathBuf> = fs::read_dir(&d).into_iter().flatten().flatten().map(|e| e.path()).filter(|p| p.is_file() && (resim_mi(p) || *p == y) && !p.file_name().is_some_and(|a| a.to_string_lossy().starts_with('.') && *p != y)).collect();
    l.sort_by(|a, b| dogal(&a.file_name().unwrap_or_default().to_string_lossy(), &b.file_name().unwrap_or_default().to_string_lossy()));
    let i = l.iter().position(|p| *p == y).unwrap_or(0);
    json!({ "l": l.iter().map(|p| p.to_string_lossy()).collect::<Vec<_>>(), "i": i })
}
fn bilgi(y: &Path) -> Value {
    let m = fs::metadata(y).ok();
    json!({ "bayt": m.as_ref().map_or(0, |m| m.len()), "zaman": m.and_then(|m| m.modified().ok()).and_then(|z| z.duration_since(UNIX_EPOCH).ok()).map_or(0, |d| d.as_secs()) })
}
pub fn bos_ad(d: &Path, ad: &str, uzanti: &str) -> PathBuf {
    (1..).map(|n| d.join(if n == 1 { format!("{ad}.{uzanti}") } else { format!("{ad} ({n}).{uzanti}") })).find(|y| !y.exists()).unwrap()
}
/// İstekten ImageMagick adımları: döndür, çevir, kırp, boyutlandır.
pub fn komut(i: &Value, hedef: &Path) -> Vec<String> {
    let y = i["yol"].as_str().unwrap_or("");
    let vektor = ["svg", "svgz"].iter().any(|u| y.to_lowercase().ends_with(u));
    let sayi = |v: &Value| v.as_f64().unwrap_or(0.0);
    let (en, boy) = (sayi(&i["en"]).round() as i64, sayi(&i["boy"]).round() as i64);
    let mut k: Vec<String> = vec![];
    if vektor {
        // Vektör, büyütülünce bulanıklaşmasın diye istenen boyda çizilir.
        let (tam, alan) = (sayi(&i["tamEn"]), i["alan"].as_array().map_or(sayi(&i["tamEn"]), |a| sayi(&a[2])));
        let kat = if en > 0 && alan > 0.0 { en as f64 / alan } else { 1.0 };
        k.extend(["-background".into(), "none".into(), "-size".into(), format!("{}x", (tam * kat).ceil().clamp(1.0, 16000.0))]);
    }
    k.push(format!("{y}[0]")); k.push("-auto-orient".into());
    let kat = if vektor && en > 0 { let a = i["alan"].as_array().map_or(sayi(&i["tamEn"]), |a| sayi(&a[2])); if a > 0.0 { en as f64 / a } else { 1.0 } } else { 1.0 };
    match i["don"].as_i64().unwrap_or(0).rem_euclid(360) { 0 => {} d => k.extend(["-rotate".into(), d.to_string()]) }
    if i["ayna"].as_bool().unwrap_or(false) { k.push("-flop".into()); }
    if let Some(a) = i["alan"].as_array() {
        let a: Vec<i64> = a.iter().map(|v| (sayi(v) * kat).round() as i64).collect();
        k.extend(["-crop".into(), format!("{}x{}+{}+{}", a[2].max(1), a[3].max(1), a[0].max(0), a[1].max(0)), "+repage".into()]);
    }
    if en > 0 && boy > 0 { k.extend(["-resize".into(), format!("{en}x{boy}!")]); }
    let b = i["bicim"].as_str().unwrap_or("png");
    if b == "jpg" { k.extend(["-background".into(), "white".into(), "-flatten".into()]); }
    if b != "png" { k.extend(["-quality".into(), i["kalite"].as_i64().unwrap_or(85).clamp(1, 100).to_string()]); }
    if b == "webp" { k.extend(["-define".into(), "webp:method=5".into()]); }
    k.push("-strip".into());
    k.push(format!("{}:{}", if b == "jpg" { "jpeg" } else { b }, hedef.display()));
    k
}
fn gecici(u: &str) -> PathBuf {
    static N: AtomicU64 = AtomicU64::new(0);
    PathBuf::from(std::env::var_os("XDG_RUNTIME_DIR").unwrap_or_else(|| "/tmp".into())).join(format!("frame-{}-{}.{u}", std::process::id(), N.fetch_add(1, Sira::Relaxed)))
}
fn uret(i: &Value) -> Result<PathBuf, String> {
    let g = gecici(i["bicim"].as_str().unwrap_or("png"));
    let o = Command::new("magick").args(["-limit", "memory", "1GiB"]).args(komut(i, &g)).stdin(Stdio::null()).output().map_err(|_| "ImageMagick bulunamadı.".to_string())?;
    if o.status.success() && g.exists() { return Ok(g); }
    let _ = fs::remove_file(&g);
    Err(format!("Resim işlenemedi: {}", String::from_utf8_lossy(&o.stderr).lines().next().unwrap_or("bilinmeyen hata")))
}
fn tasi(k: &Path, h: &Path) -> std::io::Result<()> { fs::rename(k, h).or_else(|_| { fs::copy(k, h)?; fs::remove_file(k) }) }
fn kaydet(i: &Value) -> Result<Value, String> {
    let g = uret(i)?;
    let y = Path::new(i["yol"].as_str().unwrap_or(""));
    let (d, ad) = (y.parent().unwrap_or(Path::new(".")), y.file_stem().unwrap_or_default().to_string_lossy());
    let h = bos_ad(d, &ad, i["bicim"].as_str().unwrap_or("png"));
    tasi(&g, &h).map_err(|e| { let _ = fs::remove_file(&g); format!("Kaydedilemedi: {e}") })?;
    Ok(json!({ "yol": h.to_string_lossy() }))
}
fn pano(y: &Path) -> Result<(), String> {
    use wl_clipboard_rs::copy::{MimeType, Options, Source};
    let b = fs::read(y).map_err(|e| e.to_string())?;
    Options::new().copy(Source::Bytes(b.into()), MimeType::Specific("image/png".into())).map_err(|e| format!("Kopyalanamadı: {e}"))
}
pub fn adres(y: &str) -> String {
    y.bytes().fold("file://".to_string(), |mut a, b| { if b.is_ascii_alphanumeric() || b"/-_.~".contains(&b) { a.push(b as char) } else { a += &format!("%{b:02X}") } a })
}
/// Uzun sürenler ayrı iş parçacığında yapılır, sonuç `olay` ile döner.
pub fn cagir(i: Value, olay: fn(Value)) -> Value {
    let yol = i["yol"].as_str().unwrap_or("").to_string();
    let don = move |ad: &str, no: Value, r: Result<Value, String>| olay(match r { Ok(v) => json!({ "o": ad, "no": no, "v": v }), Err(e) => json!({ "o": "hata", "is": ad, "no": no, "m": e }) });
    let no = i["no"].clone();
    match i["k"].as_str().unwrap_or("") {
        "liste" => liste(Path::new(&yol)),
        "bilgi" => bilgi(Path::new(&yol)),
        "adres" => json!(adres(&yol)),
        // Dosyanın gerçek boyutu: işlem geçici dosyaya yapılır ve ölçülür.
        "tart" => { thread::spawn(move || don("tartildi", no, uret(&i).map(|g| { let b = fs::metadata(&g).map_or(0, |m| m.len()); let _ = fs::remove_file(g); json!(b) }))); Value::Null }
        "kaydet" => { thread::spawn(move || don("kaydedildi", no, kaydet(&i))); Value::Null }
        "kopyala" => { thread::spawn(move || { let mut i = i; i["bicim"] = json!("png"); don("kopyalandi", no, uret(&i).and_then(|g| { let r = pano(&g); let _ = fs::remove_file(g); r.map(|_| Value::Null) })) }); Value::Null }
        "cop" => {
            let o = Command::new("gio").args(["trash", "--"]).arg(&yol).output();
            match o { Ok(o) if o.status.success() => Value::Null, Ok(o) => json!({ "hata": format!("Çöpe atılamadı: {}", String::from_utf8_lossy(&o.stderr).trim()) }), Err(_) => json!({ "hata": "Çöpe atılamadı: gio yok." }) }
        }
        "goster" => { let _ = Command::new("busctl").args(["--user", "call", "org.freedesktop.FileManager1", "/org/freedesktop/FileManager1", "org.freedesktop.FileManager1", "ShowItems", "ass", "1", &adres(&yol), ""]).stdout(Stdio::null()).spawn().map(|mut p| thread::spawn(move || p.wait())); Value::Null }
        _ => json!({ "hata": "bilinmeyen istek" }),
    }
}

#[cfg(test)]
mod testler {
    use super::*;
    fn klasor(ad: &str) -> PathBuf { let d = std::env::temp_dir().join(format!("frame-{ad}-{}", std::process::id())); let _ = fs::remove_dir_all(&d); fs::create_dir_all(&d).unwrap(); fs::canonicalize(d).unwrap() }
    fn olc(y: &str) -> String { String::from_utf8(Command::new("magick").args(["identify", "-format", "%m %wx%h", y]).output().unwrap().stdout).unwrap() }
    #[test]
    fn klasor_sirasi() {
        let d = klasor("sira"); for a in ["r10.png", "r2.PNG", "R1.jpg", "not.txt", ".gizli.png"] { fs::write(d.join(a), "").unwrap(); }
        let v = liste(&d.join("r2.PNG")); assert_eq!((v["i"].as_u64(), v["l"].as_array().unwrap().len()), (Some(1), 3)); assert!(v["l"][2].as_str().unwrap().ends_with("r10.png"));
        assert_eq!(liste(&d)["i"], 0); fs::remove_dir_all(d).unwrap();
    }
    #[test]
    fn kirp_boyutlandir_cevir() {
        let d = klasor("is"); let y = d.join("a b.png");
        assert!(Command::new("magick").args(["-size", "400x200", "gradient:red-blue"]).arg(&y).status().unwrap().success());
        let k = |v: Value| kaydet(&v).unwrap()["yol"].as_str().unwrap().to_string();
        assert_eq!(olc(&k(json!({ "yol": y, "bicim": "webp", "kalite": 80, "alan": [100, 50, 200, 100], "en": 100, "boy": 50 }))), "WEBP 100x50");
        assert_eq!(olc(&k(json!({ "yol": y, "bicim": "jpg", "don": 90 }))), "JPEG 200x400");
        let c = k(json!({ "yol": y, "bicim": "png" })); assert!(c.ends_with("a b (2).png")); assert!(kaydet(&json!({ "yol": d.join("yok.png"), "bicim": "png" })).is_err());
        fs::remove_dir_all(d).unwrap();
    }
    #[test]
    fn vektor_istenen_boyda_cizilir() {
        let d = klasor("svg"); let y = d.join("a.svg"); fs::write(&y, r##"<svg xmlns="http://www.w3.org/2000/svg" width="20" height="10"><path fill="#f00" d="M0 0h10v10H0z"/></svg>"##).unwrap();
        let v = kaydet(&json!({ "yol": y, "bicim": "png", "tamEn": 20, "en": 800, "boy": 400 })).unwrap(); let p = v["yol"].as_str().unwrap(); assert_eq!(olc(p), "PNG 800x400");
        // Keskin kenar: sınırın iki yanındaki noktalar tam dolu ve tam boş.
        let n = |x: u32| String::from_utf8(Command::new("magick").args([p, "-format", &format!("%[fx:p{{{x},200}}.a]"), "info:"]).output().unwrap().stdout).unwrap();
        assert_eq!((n(396).as_str(), n(404).as_str()), ("1", "0")); fs::remove_dir_all(d).unwrap();
    }
    #[test]
    fn adres_kacirir() { assert_eq!(adres("/a b/ş%.png"), "file:///a%20b/%C5%9F%25.png"); }
}
