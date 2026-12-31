import QtQuick
import qs.theme

Press {
    id: root
    property bool on: false
    property string icon
    property string detail
    readonly property color ink: on ? Colors.onAccent : Colors.paper
    base: on ? Colors.accent : Colors.inkRaised
    implicitWidth: Metrics.panel
    implicitHeight: Metrics.row

    Icon { id: glyph; x: Metrics.l; anchors.verticalCenter: parent.verticalCenter; name: root.icon; color: root.ink; visible: root.icon }
    Label {
        anchors { left: glyph.visible ? glyph.right : parent.left; leftMargin: glyph.visible ? Metrics.m : Metrics.l; right: side.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter }
        text: root.name
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: root.ink
        strong: root.on
    }
    Label { id: side; anchors { right: parent.right; rightMargin: Metrics.l; verticalCenter: parent.verticalCenter } text: root.detail; color: root.on ? root.ink : Colors.muted }
}
