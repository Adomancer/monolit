import QtQuick
// Satu baris lirik raksasa. Tiap kata terisi dari kiri dalam 100 ms saat gilirannya, lalu diam.
// tegas=false: isian mengalir terus mengikuti waktu (pembanding, lebih boros).
Flow {
    id: root
    property var kata: []      // [{ t, mulai, akhir }]
    property real waktu: 0
    property bool tegas: true
    property real ukuran: 232
    property var catatan: []
    spacing: ukuran * 0.16
    Repeater {
        model: root.kata
        Item {
            id: item
            required property var modelData
            readonly property bool aktif: root.waktu >= modelData.mulai && root.waktu < modelData.akhir
            readonly property real alir: Math.max(0, Math.min(1, (root.waktu - modelData.mulai) / (modelData.akhir - modelData.mulai)))
            property real isi: root.tegas ? (root.waktu >= modelData.mulai ? 1 : 0) : alir
            Behavior on isi {
                enabled: root.tegas
                NumberAnimation { id: anim; duration: 100; easing.type: Easing.BezierSpline; easing.bezierCurve: [.16, 1, .3, 1, 1, 1] }
            }
            FrameAnimation { running: root.tegas && anim.running; onTriggered: if (currentFrame > 1) root.catatan.push(frameTime * 1000) }
            width: dasar.implicitWidth
            height: root.ukuran * 0.80
            component Huruf: Text {
                text: item.modelData.t
                y: -root.ukuran * 0.13
                font { family: "Sofia Sans Extra Condensed"; variableAxes: ({ "wght": 900 }); pixelSize: root.ukuran; capitalization: Font.AllUppercase }
                renderType: Text.NativeRendering
            }
            Huruf { id: dasar; color: "#59f4f1f3" }
            Item {
                width: item.width * item.isi; height: root.ukuran * 1.1; y: -root.ukuran * 0.13; clip: true
                Huruf { y: 0; color: item.aktif ? "#ff8f9f" : "#f4f1f3" }
            }
        }
    }
}
