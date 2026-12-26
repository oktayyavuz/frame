import QtQuick
import frame

/* Sağdaki dışa aktarma paneli: boy, biçim, kalite ve çıkacak dosyanın gerçek boyutu. */
Rectangle {
    id: kok
    required property var g
    property var kirp: null            // etkinken {x, y, w, h}
    property int bayt: 0
    property string bicim: "webp"
    property int kalite: 85
    property real en: 0                // 0: özgün boy
    property int sonuc: -1
    property string hata: ""
    property bool mesgul: false
    property int _no: 0
    signal kaydedildi(string yol)
    signal kapat
    readonly property real kaynakEn: kirp ? kirp.w : g.en
    readonly property real kaynakBoy: kirp ? kirp.h : g.boy
    readonly property int cEn: Math.max(1, Math.round(en || kaynakEn))
    readonly property int cBoy: Math.max(1, Math.round(cEn * kaynakBoy / Math.max(1, kaynakEn)))
    color: "#1b1e24"
    function istek(k) {
        const i = { k: k, no: ++_no, yol: g.yol, bicim: bicim, kalite: kalite, don: g.don, ayna: g.ayna, tamEn: g.asil.width }
        if (kirp) i.alan = [kirp.x, kirp.y, kirp.w, kirp.h].map(Math.round)
        if (en || g.vektor) { i.en = cEn; i.boy = cBoy }
        return i
    }
    readonly property string _iz: visible && g.hazir && g.en > 0 ? [g.yol, bicim, kalite, cEn, cBoy, g.don, g.ayna, JSON.stringify(kirp)].join() : ""
    on_IzChanged: { sonuc = -1; hata = ""; if (_iz) tart.restart(); else tart.stop() }
    Timer { id: tart; interval: 350; onTriggered: Depo.cagir(kok.istek("tart")) }
    function kaydet() { if (mesgul || !g.hazir) return; tart.stop(); mesgul = true; hata = ""; Depo.cagir(istek("kaydet")) }
    Connections {
        target: Arka
        function onOlay(v) {
            const o = JSON.parse(v)
            if (o.o === "kaydedildi") { kok.mesgul = false; kok.kaydedildi(o.v.yol) }
            else if (o.o === "hata" && o.is === "kaydedildi") { kok.mesgul = false; kok.hata = o.m }
            else if (o.no !== kok._no) return
            else if (o.o === "tartildi") kok.sonuc = o.v
            else if (o.o === "hata" && o.is === "tartildi") kok.hata = o.m
        }
    }
    component Baslik: Yazi { font { pixelSize: 14; weight: Font.DemiBold } }
    component Kutu: Rectangle {
        id: b
        property alias deger: gir.text
        property string birim
        signal girildi(int n)
        function yaz(n) { if (!gir.activeFocus) gir.text = n }
        width: 121; height: 40; radius: 8; color: "#0fffffff"; border { width: gir.activeFocus ? 2 : 0; color: "#8fb4ff" }
        TextInput {
            id: gir
            anchors { fill: parent; leftMargin: 12; rightMargin: 30 }
            verticalAlignment: TextInput.AlignVCenter; color: Tema.yazi; font { family: "Onest"; pixelSize: 16; weight: Font.Medium } selectByMouse: true; clip: true
            validator: IntValidator { bottom: 1; top: 16000 }
            Accessible.role: Accessible.EditableText; Accessible.name: b.birim === "G" ? "Genişlik" : "Yükseklik"
            onActiveFocusChanged: if (activeFocus) selectAll()
            onTextEdited: if (acceptableInput) b.girildi(+text)
            Keys.onReturnPressed: kok.forceActiveFocus()
            Keys.onEscapePressed: kok.forceActiveFocus()
        }
        Yazi { anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } text: b.birim; opacity: .6; font.pixelSize: 14 }
    }
    onCEnChanged: enKutu.yaz(cEn)
    onCBoyChanged: boyKutu.yaz(cBoy)
    Keys.onReturnPressed: kaydet()

    Column {
        anchors { fill: parent; margins: 20 }
        spacing: 12
        Item {
            width: parent.width; height: 30
            Yazi { text: "Dışa aktar"; font { pixelSize: 19; weight: Font.DemiBold } anchors.verticalCenter: parent.verticalCenter }
            Dugme { anchors { right: parent.right; rightMargin: -8; verticalCenter: parent.verticalCenter } simge: "window-close"; ad: "Paneli kapat"; onTiklandi: kok.kapat() }
        }
        Baslik { text: "Boy" }
        Row { spacing: 8
            Kutu { id: enKutu; birim: "G"; onGirildi: n => kok.en = n }
            Yazi { text: "×"; anchors.verticalCenter: parent.verticalCenter; opacity: .6; font.pixelSize: 16 }
            Kutu { id: boyKutu; birim: "Y"; onGirildi: n => kok.en = n * kok.kaynakEn / kok.kaynakBoy }
        }
        Flow { width: parent.width; spacing: 6
            Repeater {
                model: kok.g.vektor ? [["256", 256], ["512", 512], ["1024", 1024], ["2048", 2048]] : [["Özgün", 0], ["Yarısı", -2], ["1920", 1920], ["1080", 1080], ["512", 512]]
                Dugme { required property var modelData; height: 32; yazi: modelData[0]; readonly property real n: modelData[1] === -2 ? kok.kaynakEn / 2 : modelData[1]; secili: Math.abs(kok.en - n) < .01; onTiklandi: { kok.forceActiveFocus(); kok.en = n } }
            }
        }
        Item { width: 1; height: 4 }
        Baslik { text: "Biçim" }
        Row { spacing: 6
            Repeater { model: [["PNG", "png"], ["JPG", "jpg"], ["WebP", "webp"], ["AVIF", "avif"]]
                Dugme { required property var modelData; yazi: modelData[0]; secili: kok.bicim === modelData[1]; onTiklandi: kok.bicim = modelData[1] } }
        }
        Item { width: 1; height: 4 }
        Item {
            width: parent.width; height: 20; opacity: kok.bicim === "png" ? .4 : 1
            Baslik { text: "Kalite" }
            Yazi { anchors.right: parent.right; text: kok.bicim === "png" ? "Kayıpsız" : kok.kalite; font.pixelSize: 14 }
        }
        Item {
            id: surgu
            width: parent.width; height: 24; enabled: kok.bicim !== "png"; opacity: enabled ? 1 : .3
            activeFocusOnTab: true; Accessible.role: Accessible.Slider; Accessible.name: "Kalite"
            Keys.onLeftPressed: kok.kalite = Math.max(10, kok.kalite - 5)
            Keys.onRightPressed: kok.kalite = Math.min(100, kok.kalite + 5)
            readonly property real p: (kok.kalite - 10) / 90
            Rectangle { y: 10; width: parent.width; height: 4; radius: 2; color: "#26ffffff" }
            Rectangle { y: 10; width: surgu.p * parent.width; height: 4; radius: 2; color: "#ffffff" }
            Rectangle { x: surgu.p * (parent.width - 18); y: 3; width: 18; height: 18; radius: 9; color: "#ffffff"; border { width: surgu.activeFocus ? 3 : 0; color: "#8fb4ff" } }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; function al(x) { kok.kalite = Math.round(10 + Math.max(0, Math.min(1, (x - 9) / (width - 18))) * 90) } onPressed: e => al(e.x); onPositionChanged: e => al(e.x) }
        }
    }
    Column {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 20 }
        spacing: 12
        Yazi { visible: kok.hata !== ""; width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 4; text: kok.hata; color: "#ff9d8f"; font.pixelSize: 14 }
        Row {
            visible: kok.hata === ""; spacing: 10
            Yazi { text: kok.sonuc < 0 ? "Hesaplanıyor" : Depo.boyut(kok.sonuc); font { pixelSize: 24; weight: Font.Bold } opacity: kok.sonuc < 0 ? .5 : 1 }
            Yazi { visible: kok.sonuc >= 0; anchors.baseline: parent.children[0].baseline; text: "şimdiki " + Depo.boyut(kok.bayt); opacity: .7; font.pixelSize: 14 }
        }
        Dugme { width: parent.width; height: 44; asil: true; enabled: !kok.mesgul; yazi: kok.mesgul ? "Kaydediliyor" : "Yeni dosya olarak kaydet"; onTiklandi: kok.kaydet() }
        Yazi { width: parent.width; text: "Aynı klasöre kaydedilir, özgün dosyaya dokunulmaz."; wrapMode: Text.Wrap; opacity: .65; font.pixelSize: 13 }
    }
}
