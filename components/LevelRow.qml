import QtQuick
import qs.theme

// A row with its own slider: name, level, value.
Stone {
    id: root
    property string name
    property string value
    property real fill: 0
    property bool muted: false
    property real nameWidth: name ? width / 3 : 0
    property color track: color.a > 0 && Qt.colorEqual(color, Colors.sunk) ? Colors.inkRaised : Colors.sunk
    readonly property color ink: muted ? Colors.muted : Colors.paper
    signal moved(fraction: real)
    signal stepped(delta: int)
    signal released                     // the pointer let go
    implicitWidth: Metrics.inner
    implicitHeight: Metrics.row
    radius: Math.min(Metrics.radiusRow, height / 2)
    color: Metrics.loose ? "transparent" : Colors.block

    Label { id: title; anchors { left: parent.left; leftMargin: root.name ? Metrics.rowInset : 0; verticalCenter: parent.verticalCenter } width: root.nameWidth; text: root.name; textFormat: Text.PlainText; elide: Text.ElideRight; strong: true; color: root.ink }
    Track {
        id: level
        anchors { left: title.right; leftMargin: root.name ? Metrics.m : Metrics.s; right: number.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter }
        height: Math.min(Metrics.rowTrack, root.height - Metrics.s * 2)
        color: root.track
        fill: root.fill
        fillColor: root.ink
    }
    Label { id: number; anchors { right: parent.right; rightMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter } width: Math.max(root.name ? Metrics.xl : Metrics.xxl, implicitWidth); horizontalAlignment: Text.AlignRight; text: root.value; strong: true; color: root.ink }
    LevelInput { id: input; visible: root.enabled; x: level.x; width: level.width; height: root.height; inset: level.least / 2; onMoved: f => root.moved(f); onStepped: d => root.stepped(d); onReleased: root.released() }
    FocusRing { visible: input.ringed }
}
