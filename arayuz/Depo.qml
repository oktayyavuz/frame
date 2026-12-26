pragma Singleton
import QtQuick
import frame

QtObject {
    function cagir(i) { return JSON.parse(Arka.cagir(JSON.stringify(i))) }
    function adres(y) { return y ? "file://" + y.split("/").map(encodeURIComponent).join("/") : "" }
    function boyut(b) { return b < 1024 ? b + " B" : b < 1048576 ? Math.round(b / 1024) + " KB" : (b / 1048576).toLocaleString(Qt.locale("tr"), "f", 1) + " MB" }
}
