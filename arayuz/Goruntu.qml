import QtQuick

/* Yakınlaşan resim. `olcek` 0 iken pencereye sığar; konum resmin ortasının kayması olarak tutulur,
   böylece karşılaştırmada iki resim aynı anda gezer. */
Item {
    id: kok
    property string yol
    property real olcek: 0
    property real kx: 0
    property real ky: 0
    property int don: 0
    property bool ayna: false
    property int zemin: 0            // 0 koyu, 1 açık, 2 kareli
    property bool gezilir: true
    readonly property var resim: yukleyici.item
    readonly property bool hazir: resim?.status === Image.Ready
    readonly property bool bozuk: resim?.status === Image.Error
    readonly property bool vektor: /\.svgz?$/i.test(yol)
    // Dosyanın kendi boyu
    property size asil: Qt.size(0, 0)
    readonly property bool yan: Math.abs(don % 180) === 90
    readonly property real en: yan ? asil.height : asil.width
    readonly property real boy: yan ? asil.width : asil.height
    readonly property real sigan: en > 0 ? Math.min(width / en, height / boy, vektor ? 1e6 : 1 / Screen.devicePixelRatio) * (vektor ? .86 : 1) : 1
    readonly property real gercek: olcek > 0 ? olcek : sigan
    readonly property rect alan: Qt.rect(width / 2 + kx - en * gercek / 2, height / 2 + ky - boy * gercek / 2, en * gercek, boy * gercek)
    signal gezildi(real olcek, real kx, real ky)
    clip: true
    onYolChanged: asil = Qt.size(0, 0)

    function sinirla(o, x, y) {
        const px = Math.max(0, (en * o - width) / 2), py = Math.max(0, (boy * o - height) / 2)
        gezildi(o, Math.max(-px, Math.min(px, x)), Math.max(-py, Math.min(py, y)))
    }
    function yaklas(kat, px, py) {
        const e = gercek, o = Math.max(Math.min(.05, sigan), Math.min(40, e * kat)), x = (px ?? width / 2) - width / 2, y = (py ?? height / 2) - height / 2
        if (o <= sigan * 1.001 && kat < 1) return gezildi(0, 0, 0)
        sinirla(o, x - (x - kx) * o / e, y - (y - ky) * o / e)
    }

    Item {
        x: kok.alan.x; y: kok.alan.y; width: kok.alan.width; height: kok.alan.height
        Rectangle { anchors.fill: parent; visible: kok.zemin === 1 && kok.hazir; color: "#ffffff" }
        Image {
            anchors.fill: parent; visible: kok.zemin === 2 && kok.hazir; fillMode: Image.Tile
            source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24'><path fill='%23c9cdd3' d='M0 0h24v24H0z'/><path fill='%23f4f5f7' d='M0 0h12v12H0zM12 12h12v12H12z'/></svg>"
        }
        Item {
            anchors.centerIn: parent; width: kok.asil.width * kok.gercek; height: kok.asil.height * kok.gercek
            rotation: kok.don
            Item {
                anchors.fill: parent
                transform: Scale { origin.x: width / 2; origin.y: height / 2; xScale: kok.ayna && !kok.yan ? -1 : 1; yScale: kok.ayna && kok.yan ? -1 : 1 }
                Loader {
                    id: yukleyici
                    anchors.fill: parent; opacity: keskin.visible ? 0 : 1
                    sourceComponent: /\.gif$/i.test(kok.yol) ? oynayan : duran
                }
                Image { id: keskin; anchors.fill: parent; visible: status === Image.Ready && kok.vektor; asynchronous: true; cache: false }
            }
        }
    }
    Component { id: duran; Image { source: Depo.adres(kok.yol); asynchronous: true; autoTransform: true; cache: false; mipmap: true; smooth: kok.gercek < 3; onStatusChanged: if (status === Image.Ready) kok.asil = Qt.size(implicitWidth, implicitHeight) } }
    Component { id: oynayan; AnimatedImage { source: Depo.adres(kok.yol); autoTransform: true; cache: false; smooth: kok.gercek < 3; onStatusChanged: if (status === Image.Ready) kok.asil = Qt.size(implicitWidth, implicitHeight) } }
    // Vektör, durulan yakınlıkta yeniden çizilir.
    Timer {
        id: ciz
        interval: 120
        onTriggered: {
            const n = Math.min(kok.gercek * Screen.devicePixelRatio, 7000 / Math.max(kok.asil.width, kok.asil.height))
            keskin.sourceSize = Qt.size(Math.ceil(kok.asil.width * n), Math.ceil(kok.asil.height * n)); keskin.source = Depo.adres(kok.yol)
        }
    }
    readonly property string _iz: vektor && asil.width > 0 ? yol + gercek : ""
    on_IzChanged: { if (!_iz) keskin.source = ""; else ciz.restart() }

    MouseArea {
        anchors.fill: parent; enabled: kok.gezilir; cursorShape: pressed && kok.olcek > 0 ? Qt.ClosedHandCursor : Qt.ArrowCursor
        property point b
        onPressed: e => b = Qt.point(e.x - kok.kx, e.y - kok.ky)
        onPositionChanged: e => { if (kok.olcek > 0) kok.sinirla(kok.olcek, e.x - b.x, e.y - b.y) }
        onDoubleClicked: e => kok.olcek > 0 ? kok.gezildi(0, 0, 0) : kok.yaklas(Math.max(1.001, 1 / Screen.devicePixelRatio / kok.sigan), e.x, e.y)
    }
    WheelHandler { acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad; onWheel: e => kok.yaklas(Math.pow(1.0016, e.angleDelta.y), e.x, e.y) }
    PinchHandler { target: null; property real o; onActiveChanged: if (active) o = kok.gercek; onActiveScaleChanged: if (active) kok.yaklas(o * activeScale / kok.gercek, centroid.position.x, centroid.position.y) }
}
