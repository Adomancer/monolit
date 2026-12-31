import QtQuick
import Quickshell
Item {
    id: root
    property bool jalan: true
    readonly property bool tegas: Quickshell.env("TEGAS") !== "0"
    readonly property var data_: tegas ? l.catatan : c.data
    width: 1420; height: 480
    Lirik {
        id: l
        x: 36; width: 1380; anchors.bottom: parent.bottom; anchors.bottomMargin: 80
        tegas: root.tegas
        kata: [{ t: "Tinggal", mulai: 0, akhir: 600 }, { t: "kita", mulai: 600, akhir: 1000 }, { t: "berdua", mulai: 1000, akhir: 1900 }, { t: "di", mulai: 1900, akhir: 2150 }, { t: "sini", mulai: 2150, akhir: 2800 }]
        NumberAnimation on waktu { from: 0; to: 3000; duration: 3000; loops: Animation.Infinite; running: root.jalan && !root.tegas }
    }
    // Hanya bangun di batas kata berikutnya, tidak setiap frame.
    Timer {
        readonly property var batas: [0, 600, 1000, 1900, 2150, 2800, 3000]
        property int i: 0
        running: root.jalan && root.tegas; repeat: true; interval: 1
        onTriggered: { l.waktu = i === 6 ? -1 : batas[i]; interval = i === 6 ? 50 : batas[i + 1] - batas[i]; i = (i + 1) % 7; }
    }
    Pencatat { id: c; running: root.jalan && !root.tegas }
}
