//! Frame: resim görüntüleyici. `frame <resim ya da klasör>` ile açılır.
mod kopru;

use cxx_qt_lib::{QGuiApplication, QQmlApplicationEngine, QString, QUrl};
use std::{env, path::Path, process::ExitCode};

pub const KIMLIK: &str = "io.github.oktayyavuz.frame";

/// İlk bağımsız değişken; `file://` adresi de olabilir.
pub fn dosya() -> String {
    let a = env::args().nth(1).unwrap_or_default();
    if a.is_empty() { return a; }
    let y = a.strip_prefix("file://").map_or(a.clone(), |s| {
        let (b, mut o, mut i) = (s.as_bytes(), Vec::new(), 0);
        while i < b.len() {
            match (b[i], s.get(i + 1..i + 3).and_then(|h| u8::from_str_radix(h, 16).ok())) { (b'%', Some(h)) => { o.push(h); i += 3 } (c, _) => { o.push(c); i += 1 } }
        }
        String::from_utf8_lossy(&o).into_owned()
    });
    std::path::absolute(Path::new(&y)).map_or(y, |p| p.to_string_lossy().into_owned())
}
fn main() -> ExitCode {
    match env::args().nth(1).as_deref() {
        Some("--surum" | "--version") => { println!("frame {}", env!("CARGO_PKG_VERSION")); return ExitCode::SUCCESS }
        Some("-h" | "--yardim" | "--help") => { println!("Frame: resim görüntüleyici\n\n  frame <resim ya da klasör>\n  frame --surum"); return ExitCode::SUCCESS }
        _ => {}
    }
    // Dosya seçme penceresi masaüstünün kendisinden (portal) gelsin. Başlatılan programlara geçmesin diye hemen silinir.
    unsafe { std::env::set_var("QT_QPA_PLATFORMTHEME", "xdgdesktopportal"); }
    let mut app = QGuiApplication::new();
    unsafe { std::env::remove_var("QT_QPA_PLATFORMTHEME"); }
    QGuiApplication::set_desktop_file_name(&QString::from(KIMLIK));
    if let Some(a) = app.as_mut() { a.set_application_name(&QString::from("Frame")); }
    let mut m = QQmlApplicationEngine::new();
    if let Some(m) = m.as_mut() { m.load(&QUrl::from("qrc:/qt/qml/frame/arayuz/Ana.qml")); }
    std::process::exit(app.as_mut().map_or(1, |a| a.exec()));
}
