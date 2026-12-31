import QtQuick
import qs.theme

// A giant value on a block that fills from the left. Text flips colour where the fill covers it.
Item {
    id: root
    property string value
    property string label
    property string icon
    property real fill: 0
    property color fillColor: Colors.paper
    property bool interactive: false
    signal moved(fraction: real)
    signal stepped(delta: int)
    property real shown: fill
    Behavior on shown { Move { duration: Motion.value } }

    implicitWidth: Metrics.panel
    implicitHeight: Metrics.block
    Accessible.role: Accessible.ProgressBar
    Accessible.name: `${label} ${value}`

    component Face: Item {
        id: face
        property color ink
        width: root.width
        height: root.height
        Display {
            id: number
            // Capitals sit a little high in the line box; this centres them on the block.
            anchors { left: parent.left; leftMargin: Metrics.l; verticalCenter: parent.verticalCenter; verticalCenterOffset: Metrics.s }
            text: root.value
            color: face.ink
            font.pixelSize: Fonts.huge
        }
        Label {
            anchors { right: parent.right; top: parent.top; rightMargin: Metrics.l; topMargin: Metrics.m }
            text: root.label
            color: face.ink
        }
        Icon {
            anchors { right: parent.right; bottom: parent.bottom; rightMargin: Metrics.l; bottomMargin: Metrics.m }
            name: root.icon
            color: face.ink
            font.pixelSize: Fonts.large
        }
    }
    Rectangle { anchors.fill: parent; color: Colors.inkRaised }
    Face { ink: Colors.paper }
    Rectangle {
        width: Math.round(root.width * Math.max(0, Math.min(1, root.shown)))
        height: root.height
        color: root.fillColor
        clip: true
        Face { ink: Colors.ink }
    }
    Loader {
        anchors.fill: parent
        active: root.interactive
        sourceComponent: LevelInput { onMoved: f => root.moved(f); onStepped: d => root.stepped(d) }
    }
}
