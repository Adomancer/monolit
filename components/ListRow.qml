import QtQuick
import qs.theme

// A row in a group. On its own over the wallpaper it needs a solid `ground`.
Press {
    id: root
    property bool on: false
    property string icon
    property string detail
    property color ground: Colors.row
    readonly property color ink: on ? Colors.accentInk : Colors.paper
    base: on ? Colors.accent : ground
    radius: Math.min(Metrics.radiusRow, height / 2)
    implicitWidth: Metrics.inner
    implicitHeight: Metrics.row

    Icon { id: glyph; x: Metrics.rowInset; anchors.verticalCenter: parent.verticalCenter; name: root.icon; color: root.ink; visible: root.icon }
    Label {
        anchors { left: glyph.visible ? glyph.right : parent.left; leftMargin: glyph.visible ? Metrics.m : Metrics.rowInset; right: side.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter }
        text: root.name
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: root.ink
        strong: root.on
    }
    Label { id: side; anchors { right: parent.right; rightMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter } text: root.detail; color: root.on ? root.ink : Colors.muted }
}
