import QtQuick
import qs.components
import qs.theme

// A row in a card of the settings window: a name, a word about it, and a control at the end.
// SettingRow does the same for options of the config; this one is for pages with content of their own.
Stone {
    id: root
    property bool first: true
    property bool last: true
    property string title
    property string hint
    default property alias control: box.data
    height: Math.max(hint ? Metrics.rowTall : Metrics.row, box.height + Metrics.s * 2)
    radius: Metrics.radiusJoint
    topLeftRadius: first ? Metrics.radiusCard : radius
    topRightRadius: topLeftRadius
    bottomLeftRadius: last ? Metrics.radiusCard : radius
    bottomRightRadius: bottomLeftRadius
    color: Colors.inkRaised
    Column {
        anchors { left: parent.left; leftMargin: Metrics.m; right: box.left; rightMargin: Metrics.s; verticalCenter: parent.verticalCenter }
        Label { width: parent.width; text: root.title; textFormat: Text.PlainText; elide: Text.ElideRight }
        Label { width: parent.width; visible: root.hint; text: root.hint; textFormat: Text.PlainText; elide: Text.ElideRight; color: Colors.muted; font.pixelSize: Fonts.small }
    }
    Item { id: box; width: childrenRect.width; height: childrenRect.height; anchors { right: parent.right; rightMargin: Metrics.s; verticalCenter: parent.verticalCenter } }
}
