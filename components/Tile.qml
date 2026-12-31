import QtQuick
import qs.theme

Press {
    id: root
    property bool on: false
    property string icon
    readonly property color ink: on ? Colors.onAccent : Colors.paper
    base: on ? Colors.accent : Colors.inkRaised
    implicitWidth: (Metrics.panel - Metrics.gap * 2) / 3
    implicitHeight: Metrics.tile
    Accessible.checkable: true
    Accessible.checked: on

    Icon { x: Metrics.m; y: Metrics.m; name: root.icon; color: root.ink; font.pixelSize: Fonts.large }
    Label {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: Metrics.m }
        text: root.name
        elide: Text.ElideRight
        color: root.ink
    }
}
