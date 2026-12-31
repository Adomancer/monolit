import QtQuick
// Balok yang bergeser dari tepi kiri atau kanan wadahnya.
Item {
    id: root
    property bool kiri: false
    property bool buka: false
    property real geser: 1
    readonly property alias data_: pencatat.data
    default property alias isi: balok.data
    width: 480; clip: true
    onBukaChanged: { anim.stop(); anim.to = buka ? 0 : 1; anim.start(); }
    NumberAnimation {
        id: anim
        target: root; property: "geser"
        duration: root.buka ? 220 : 140
        easing.type: Easing.BezierSpline
        easing.bezierCurve: root.buka ? [.16, 1, .3, 1, 1, 1] : [.7, 0, .84, 0, 1, 1]
    }
    Rectangle { id: balok; width: parent.width; height: parent.height; x: (root.kiri ? -1 : 1) * width * root.geser; color: "#0b0b12" }
    Pencatat { id: pencatat; running: anim.running }
}
