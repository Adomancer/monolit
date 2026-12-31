import QtQuick
import qs.theme

// A row that is its own slider: the fill runs behind the text and flips its colour.
Item {
    id: root
    property string name
    property string value
    property real fill: 0
    property bool muted: false
    property color ground: Colors.inkRaised
    signal moved(fraction: real)
    signal stepped(delta: int)
    implicitWidth: Metrics.panel
    implicitHeight: Metrics.row

    component Face: Item {
        id: face
        property color ink
        width: root.width
        height: root.height
        Label { anchors { left: parent.left; leftMargin: Metrics.l; right: number.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter } text: root.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: face.ink }
        Label { id: number; anchors { right: parent.right; rightMargin: Metrics.l; verticalCenter: parent.verticalCenter } text: root.value; strong: true; color: face.ink }
    }
    Rectangle { anchors.fill: parent; color: root.ground }
    Face { ink: root.muted ? Colors.muted : Colors.paper }
    Rectangle {
        width: Math.round(root.width * Math.max(0, Math.min(1, root.fill)))
        height: root.height
        clip: true
        color: root.muted ? Colors.muted : Colors.paper
        Face { ink: Colors.ink }
    }
    LevelInput { visible: root.enabled; anchors.fill: parent; onMoved: f => root.moved(f); onStepped: d => root.stepped(d) }
}
