import QtQuick

/* Kırpma çerçevesi. `s` resmin kendi noktalarıyla {x, y, w, h}. */
Item {
    id: kok
    required property var g            // Goruntu
    property var s: ({ x: 0, y: 0, w: 1, h: 1 })
    property real oran: 0              // 0 serbest
    readonly property real k: g.gercek
    readonly property rect e: Qt.rect(g.alan.x + s.x * k, g.alan.y + s.y * k, s.w * k, s.h * k)
    function kur() { s = { x: 0, y: 0, w: g.en, h: g.boy }; if (oran) oranla() }
    function oranla() {
        let w = s.w, h = w / oran
        if (h > g.boy) { h = g.boy; w = h * oran }
        if (w > g.en) { w = g.en; h = w / oran }
        yerlestir(s.x + (s.w - w) / 2, s.y + (s.h - h) / 2, w, h)
    }
    function yerlestir(x, y, w, h) { s = { x: Math.max(0, Math.min(g.en - w, x)), y: Math.max(0, Math.min(g.boy - h, y)), w: w, h: h } }
    onOranChanged: if (oran) oranla()
    // yx, yy: -1 sol/üst kenar, 1 sağ/alt kenar, 0 sabit
    function cek(b, yx, yy, dx, dy) {
        let x1 = b.x, y1 = b.y, x2 = b.x + b.w, y2 = b.y + b.h
        if (yx < 0) x1 = Math.max(0, Math.min(x2 - 8, x1 + dx)); if (yx > 0) x2 = Math.min(g.en, Math.max(x1 + 8, x2 + dx))
        if (yy < 0) y1 = Math.max(0, Math.min(y2 - 8, y1 + dy)); if (yy > 0) y2 = Math.min(g.boy, Math.max(y1 + 8, y2 + dy))
        if (oran) {
            let w = x2 - x1, h = y2 - y1
            if (yx && (!yy || w / h > oran)) h = w / oran; else w = h * oran
            const ew = yx < 0 ? x2 : g.en - x1, eh = yy < 0 ? y2 : g.boy - y1, kat = Math.min(1, ew / w, eh / h)
            w *= kat; h *= kat
            if (yx < 0) x1 = x2 - w; if (yy < 0) y1 = y2 - h
            x2 = x1 + w; y2 = y1 + h
        }
        s = { x: x1, y: y1, w: x2 - x1, h: y2 - y1 }
    }
    component Golge: Rectangle { color: "#a6000000" }
    Golge { x: 0; y: 0; width: kok.width; height: kok.e.y }
    Golge { x: 0; y: kok.e.y + kok.e.height; width: kok.width; height: Math.max(0, kok.height - y) }
    Golge { x: 0; y: kok.e.y; width: kok.e.x; height: kok.e.height }
    Golge { x: kok.e.x + kok.e.width; y: kok.e.y; width: Math.max(0, kok.width - x); height: kok.e.height }
    Rectangle {
        x: kok.e.x; y: kok.e.y; width: kok.e.width; height: kok.e.height; color: "transparent"; border { color: "#ffffff"; width: 2 }
        Repeater { model: 2; Rectangle { required property int index; visible: tasi.pressed; x: parent.width * (index + 1) / 3; width: 1; height: parent.height; color: "#80ffffff" } }
        Repeater { model: 2; Rectangle { required property int index; visible: tasi.pressed; y: parent.height * (index + 1) / 3; height: 1; width: parent.width; color: "#80ffffff" } }
        MouseArea {
            id: tasi
            property var b; property point p
            anchors.fill: parent; cursorShape: Qt.SizeAllCursor
            onPressed: e => { b = kok.s; p = mapToItem(kok, e.x, e.y) }
            onPositionChanged: e => { const n = mapToItem(kok, e.x, e.y); kok.yerlestir(b.x + (n.x - p.x) / kok.k, b.y + (n.y - p.y) / kok.k, b.w, b.h) }
        }
        Repeater {
            model: [[-1, -1], [0, -1], [1, -1], [-1, 0], [1, 0], [-1, 1], [0, 1], [1, 1]]
            Item {
                id: tut
                required property var modelData
                readonly property bool kose: modelData[0] !== 0 && modelData[1] !== 0
                width: modelData[0] ? 28 : Math.max(28, parent.width - 56); height: modelData[1] ? 28 : Math.max(28, parent.height - 56)
                x: (modelData[0] + 1) / 2 * parent.width - width / 2; y: (modelData[1] + 1) / 2 * parent.height - height / 2
                Rectangle { visible: tut.kose; anchors.centerIn: parent; width: 14; height: 14; radius: 7; color: "#ffffff" }
                MouseArea {
                    property var b; property point p
                    anchors.fill: parent
                    cursorShape: tut.kose ? (tut.modelData[0] === tut.modelData[1] ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor) : tut.modelData[0] ? Qt.SizeHorCursor : Qt.SizeVerCursor
                    onPressed: e => { b = kok.s; p = mapToItem(kok, e.x, e.y) }
                    onPositionChanged: e => { const n = mapToItem(kok, e.x, e.y); kok.cek(b, tut.modelData[0], tut.modelData[1], (n.x - p.x) / kok.k, (n.y - p.y) / kok.k) }
                }
            }
        }
    }
}
