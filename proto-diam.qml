//@ pragma ShellId monolit-proto-diam
import QtQuick
import Quickshell
import "prototipe/gerak"

// Beban diam: tiga jendela terpasang, tidak ada animasi. JALAN=1 menyalakan lirik.
ShellRoot {
    readonly property bool jalan: Quickshell.env("JALAN") === "1"
    FontLoader { source: "aset/font/SofiaSans.ttf" }
    FontLoader { source: "aset/font/SofiaSansExtraCondensed.ttf" }
    Jendela { nama: "lirik"; anchors { left: true; right: true; bottom: true } implicitHeight: 480; LirikJalan { jalan: parent.parent.visible && Quickshell.env("JALAN") === "1" } }
    Jendela { nama: "kanan"; anchors { top: true; bottom: true; right: true } implicitWidth: 480; BalokIsi { height: parent.height; IsiKanan {} } }
    Jendela { nama: "kiri"; anchors { top: true; bottom: true; left: true } implicitWidth: 480; BalokIsi { kiri: true; height: parent.height; IsiKiri {} } }
}
