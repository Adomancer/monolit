import QtQuick
import qs.theme

// A full-height cell in the bar. Hover raises it; there are no rounded highlights.
Rectangle {
    id: root
    property color base: "transparent"
    property string name
    default property alias content: row.data
    signal clicked
    signal menuRequested
    signal scrolled(delta: int)

    implicitWidth: row.implicitWidth + Metrics.s * 2
    implicitHeight: Metrics.module
    color: hover.hovered && base.a === 0 ? Colors.inkRaised : base
    Accessible.role: Accessible.Button
    Accessible.name: name

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: Metrics.xs
    }
    HoverHandler { id: hover }
    TapHandler { onTapped: root.clicked() }
    TapHandler { acceptedButtons: Qt.RightButton; onTapped: root.menuRequested() }
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        property real rest: 0
        onWheel: event => {
            rest += event.angleDelta.y / 120;
            const whole = Math.trunc(rest);
            if (whole) { rest -= whole; root.scrolled(whole); }
        }
    }
}
