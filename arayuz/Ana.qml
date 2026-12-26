import QtQuick
import QtQuick.Window
import QtQuick.Dialogs
import frame

Window {
    id: kok
    property var l: []
    property int i: -1
    readonly property string yol: l[i] ?? ""
    property var bilgi: ({ bayt: 0 })
    property real olcek: 0
    property real kx: 0
    property real ky: 0
    property int don: 0
    property bool ayna: false
    property int zemin: 0
    property bool panel: false
    property bool kirpiyor: false
    property int karsi: -1             // karşılaştırmada sağdaki resim
    readonly property bool tam: visibility === Window.FullScreen
    readonly property string ad: yol.split("/").pop()
    width: Math.min(1280, Screen.width * .8); height: Math.min(860, Screen.height * .82)
    minimumWidth: 640; minimumHeight: 480
    visible: true; color: "#121418"
    title: ad ? ad + " - Frame" : "Frame"

    function ac(y) { const v = Depo.cagir({ k: "liste", yol: y }); l = v.l; git(v.i) }
    function git(n) {
        if (!l.length) { i = -1; return }
        i = (n + l.length) % l.length; sifirla(); don = 0; ayna = false; kirpiyor = false
        bilgi = Depo.cagir({ k: "bilgi", yol: yol }); panelE.en = 0
        if (karsi >= 0) karsi = Math.min(karsi, l.length - 1)
    }
    function sifirla() { olcek = 0; kx = 0; ky = 0 }
    function gez(d) { if (karsi >= 0) { karsi = (karsi + d + l.length) % l.length; if (karsi === i && l.length > 1) karsi = (karsi + d + l.length) % l.length } else git(i + d) }
    function don90(d) { don = (don + d + 360) % 360; kirpiyor = false; sifirla() }
    function karsilastir() { if (karsi >= 0) karsi = -1; else if (l.length > 1) { panel = false; kirpiyor = false; karsi = (i + 1) % l.length } sifirla() }
    function kirp() { if (karsi >= 0) karsi = -1; kirpiyor = !kirpiyor; sifirla(); if (kirpiyor) { panel = true; Qt.callLater(cerceve.kur) } }
    function kopyala() { if (g.hazir) Depo.cagir(Object.assign(panelE.istek("kopyala"), { en: 0, boy: 0 }, g.vektor ? { en: Math.round(kirpiyor ? cerceve.s.w : g.en) * 2, boy: Math.round(kirpiyor ? cerceve.s.h : g.boy) * 2 } : {})) }
    function cope() {
        if (!yol) return
        const y = yol, a = ad, r = Depo.cagir({ k: "cop", yol: y })
        if (r?.hata) return bildir(r.hata)
        const n = i; karsi = -1; l = l.filter(x => x !== y); i = -1
        if (l.length) git(Math.min(n, l.length - 1))
        bildir(a + " çöpe atıldı")
    }
    function bildir(m) { bild.text = m; bildSure.restart() }
    function tamEkran() { kok.visibility = tam ? Window.Windowed : Window.FullScreen }
    Component.onCompleted: { Arka.hazir(); const d = Arka.dosya(); if (d) ac(d); alan.forceActiveFocus() }
    Connections { target: Arka; function onOlay(v) { const o = JSON.parse(v); if (o.o === "kopyalandi") kok.bildir("Resim kopyalandı"); else if (o.o === "hata" && o.is === "kopyalandi") kok.bildir(o.m) } }
    FileDialog { id: sec; title: "Resim aç"; nameFilters: ["Resimler (*.png *.jpg *.jpeg *.webp *.gif *.svg *.avif *.heic *.jxl *.bmp *.ico *.tif *.tiff *.psd)", "Bütün dosyalar (*)"]; onAccepted: kok.ac(decodeURIComponent(selectedFile.toString().replace("file://", ""))) }

    Item {
        id: alan
        anchors.fill: parent; focus: true
        Keys.onPressed: e => {
            const c = e.modifiers & Qt.ControlModifier; e.accepted = true
            switch (e.key) {
            case Qt.Key_Left: case Qt.Key_PageUp: case Qt.Key_Backspace: return kok.gez(-1)
            case Qt.Key_Right: case Qt.Key_PageDown: case Qt.Key_Space: return kok.gez(1)
            case Qt.Key_Home: return kok.git(0)
            case Qt.Key_End: return kok.git(kok.l.length - 1)
            case Qt.Key_Plus: case Qt.Key_Equal: case Qt.Key_Up: return g.yaklas(1.25)
            case Qt.Key_Minus: case Qt.Key_Down: return g.yaklas(.8)
            case Qt.Key_0: return kok.sifirla()
            case Qt.Key_1: return g.yaklas(1 / Screen.devicePixelRatio / g.gercek)
            case Qt.Key_R: return kok.don90(e.modifiers & Qt.ShiftModifier ? -90 : 90)
            case Qt.Key_M: kok.ayna = !kok.ayna; return
            case Qt.Key_B: kok.zemin = (kok.zemin + 1) % 3; return
            case Qt.Key_C: return c ? kok.kopyala() : kok.kirp()
            case Qt.Key_K: return kok.karsilastir()
            case Qt.Key_E: kok.karsi = -1; kok.panel = !kok.panel; if (!kok.panel) kok.kirpiyor = false; return
            case Qt.Key_S: if (c) { if (kok.panel) panelE.kaydet(); else kok.panel = true } return
            case Qt.Key_O: if (c) sec.open(); return
            case Qt.Key_F: case Qt.Key_F11: return kok.tamEkran()
            case Qt.Key_Delete: return kok.cope()
            case Qt.Key_Return: case Qt.Key_Enter: if (kok.panel) panelE.kaydet(); return
            case Qt.Key_Escape: if (kok.kirpiyor) kok.kirp(); else if (kok.panel) kok.panel = false; else if (kok.karsi >= 0) kok.karsilastir(); else if (kok.tam) kok.tamEkran(); else kok.close(); return
            }
            e.accepted = false
        }
        DropArea { anchors.fill: parent; onDropped: d => { if (d.hasUrls) kok.ac(decodeURIComponent(d.urls[0].toString().replace("file://", ""))) } }

        // ---- üst çubuk ----
        Item {
            id: ust
            width: parent.width; height: kok.tam ? 0 : 54; visible: !kok.tam; z: 5
            Row {
                anchors { left: parent.left; leftMargin: 18; right: araclar.left; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 12; clip: true
                Yazi { id: adY; text: kok.ad; width: Math.min(implicitWidth, parent.width - 230); elide: Text.ElideMiddle; font { pixelSize: 16; weight: Font.DemiBold } }
                Yazi { anchors.baseline: adY.baseline; visible: g.hazir && kok.karsi < 0; text: Math.round(g.en) + " × " + Math.round(g.boy) + "   " + Depo.boyut(kok.bilgi.bayt) + "   %" + Math.round(g.gercek * Screen.devicePixelRatio * 100); font.pixelSize: 14; opacity: .7 }
            }
            Row {
                id: araclar
                visible: kok.yol !== ""; anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } spacing: 2
                Dugme { simge: "transform-crop"; ad: "Kırp"; tus: "C"; secili: kok.kirpiyor; onTiklandi: kok.kirp() }
                Dugme { simge: "object-rotate-right"; ad: "Döndür"; tus: "R"; onTiklandi: kok.don90(90) }
                Dugme { simge: "view-split-left-right"; ad: "Karşılaştır"; tus: "K"; secili: kok.karsi >= 0; enabled: kok.l.length > 1; onTiklandi: kok.karsilastir() }
                Dugme { simge: "contrast"; ad: "Zemini değiştir"; tus: "B"; onTiklandi: kok.zemin = (kok.zemin + 1) % 3 }
                Dugme { simge: "edit-copy"; ad: "Kopyala"; tus: "Ctrl+C"; onTiklandi: kok.kopyala() }
                Dugme { simge: "folder-open"; ad: "Klasörde göster"; onTiklandi: Depo.cagir({ k: "goster", yol: kok.yol }) }
                Dugme { simge: "edit-delete"; ad: "Çöpe at"; tus: "Del"; onTiklandi: kok.cope() }
                Item { width: 8; height: 1 }
                Dugme { yazi: "Dışa aktar"; secili: kok.panel; onTiklandi: { kok.karsi = -1; kok.panel = !kok.panel; if (!kok.panel) kok.kirpiyor = false } }
            }
        }
        // ---- resim ----
        Item {
            id: sahne
            anchors { left: parent.left; right: parent.right; rightMargin: kok.panel ? panelE.width : 0; top: ust.bottom; bottom: serit.top }
            Goruntu {
                id: g
                width: kok.karsi >= 0 ? parent.width / 2 - 1 : parent.width; height: parent.height - (kok.karsi >= 0 ? 34 : 0)
                yol: kok.yol; olcek: kok.olcek; kx: kok.kx; ky: kok.ky; don: kok.don; ayna: kok.ayna; zemin: kok.zemin; gezilir: !kok.kirpiyor
                onGezildi: (o, x, y) => { if (kok.kirpiyor) return; kok.olcek = o; kok.kx = x; kok.ky = y }
            }
            Kirp { id: cerceve; g: g; anchors.fill: g; visible: kok.kirpiyor && g.hazir }
            Item {
                visible: kok.karsi >= 0; anchors.fill: parent
                Rectangle { x: parent.width / 2 - 1; width: 2; height: parent.height; color: "#2a2e36" }
                Goruntu {
                    id: g2
                    x: parent.width / 2 + 1; width: parent.width / 2 - 1; height: parent.height - 34; yol: kok.l[kok.karsi] ?? ""; zemin: kok.zemin
                    // Farklı boydaki iki resim ekranda aynı büyüklükte durur.
                    olcek: kok.olcek > 0 && en > 0 ? kok.olcek * g.en / en : 0; kx: kok.kx; ky: kok.ky
                    onGezildi: (o, x, y) => { kok.olcek = o > 0 ? o * en / g.en : 0; kok.kx = x; kok.ky = y }
                }
                component Alt: Yazi { property var r; y: sahne.height - 27; width: sahne.width / 2 - 32; elide: Text.ElideMiddle; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 14; text: r.yol.split("/").pop() + "   " + Math.round(r.en) + " × " + Math.round(r.boy) + "   " + (kok.karsi >= 0 ? Depo.boyut(Depo.cagir({ k: "bilgi", yol: r.yol }).bayt) : "") }
                Alt { x: 16; r: g }
                Alt { x: sahne.width / 2 + 16; r: g2 }
            }
            // Kırpma oranları
            Rectangle {
                visible: kok.kirpiyor; anchors { bottom: parent.bottom; bottomMargin: 14; horizontalCenter: parent.horizontalCenter } width: oranlar.width + 12; height: 44; radius: 10; color: "#f01b1e24"
                Row { id: oranlar; anchors.centerIn: parent; spacing: 4
                    Repeater { model: [["Serbest", 0], ["1:1", 1], ["4:5", .8], ["16:9", 16 / 9], ["9:16", 9 / 16]]
                        Dugme { required property var modelData; height: 32; yazi: modelData[0]; secili: cerceve.oran === modelData[1]; onTiklandi: cerceve.oran = modelData[1] } } }
            }
            Column {
                visible: kok.yol === "" || g.bozuk; anchors.centerIn: parent; spacing: 16
                Yazi { anchors.horizontalCenter: parent.horizontalCenter; text: g.bozuk ? "Bu dosya açılamadı" : "Bir resmi buraya sürükle"; font { pixelSize: 22; weight: Font.DemiBold } }
                Dugme { anchors.horizontalCenter: parent.horizontalCenter; asil: true; yazi: "Dosya seç"; onTiklandi: sec.open() }
            }
        }
        Disa {
            id: panelE
            visible: kok.panel && kok.yol !== ""; g: g; kirp: kok.kirpiyor && g.hazir ? cerceve.s : null; bayt: kok.bilgi.bayt
            width: 312; anchors { right: parent.right; top: ust.bottom; bottom: parent.bottom }
            onKapat: { kok.panel = false; kok.kirpiyor = false; alan.forceActiveFocus() }
            onKaydedildi: y => { const simdi = kok.yol; kok.l = Depo.cagir({ k: "liste", yol: simdi }).l; kok.i = kok.l.indexOf(simdi); kok.bildir("Kaydedildi: " + y.split("/").pop()); alan.forceActiveFocus() }
        }
        // ---- klasördeki resimler ----
        ListView {
            id: serit
            readonly property bool acik: kok.l.length > 1 && !kok.tam
            anchors { left: parent.left; right: sahne.right; bottom: parent.bottom }
            height: acik ? 84 : 0; visible: acik; orientation: ListView.Horizontal; spacing: 6; leftMargin: 14; rightMargin: 14; clip: true; cacheBuffer: 600
            model: acik ? kok.l : []; currentIndex: kok.karsi >= 0 ? kok.karsi : kok.i
            highlightMoveDuration: Tema.duragan ? 0 : 160; preferredHighlightBegin: width / 2 - 32; preferredHighlightEnd: width / 2 + 32; highlightRangeMode: ListView.ApplyRange
            delegate: Item {
                id: k
                required property string modelData
                required property int index
                readonly property bool etkin: index === kok.i || index === kok.karsi
                width: 64; height: 84
                Rectangle { y: 10; width: 64; height: 64; radius: 8; color: k.etkin ? "#ffffff" : kf.containsMouse ? "#24ffffff" : "#0dffffff" }
                Image { x: k.etkin ? 3 : 0; y: k.etkin ? 13 : 10; width: k.etkin ? 58 : 64; height: width; source: Depo.adres(k.modelData); sourceSize: Qt.size(128, 128); asynchronous: true; autoTransform: true; fillMode: Image.PreserveAspectFit; Rectangle { anchors.fill: parent; z: -1; radius: 6; color: "#22262d"; visible: k.etkin } }
                MouseArea { id: kf; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: kok.karsi >= 0 ? kok.karsi = k.index : kok.git(k.index) }
                Accessible.role: Accessible.Button; Accessible.name: k.modelData.split("/").pop()
            }
        }
        Rectangle {
            visible: bildSure.running; anchors { horizontalCenter: sahne.horizontalCenter; bottom: serit.top; bottomMargin: 18 } width: Math.min(sahne.width - 40, bild.implicitWidth + 36); height: 42; radius: 10; color: "#2a2e36"
            Yazi { id: bild; anchors.centerIn: parent; width: Math.min(implicitWidth, sahne.width - 70); elide: Text.ElideMiddle; font.pixelSize: 15 }
            Timer { id: bildSure; interval: 2600 }
        }
    }
}
