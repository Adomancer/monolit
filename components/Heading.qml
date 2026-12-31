import QtQuick
import qs.theme

Item {
    id: root
    property string text
    property string action
    signal clicked
    implicitWidth: Metrics.panel
    implicitHeight: Metrics.module * 2
    Accessible.role: Accessible.Heading
    Accessible.name: text

    Display { anchors { left: parent.left; leftMargin: Metrics.l; right: button.left; bottom: parent.bottom; bottomMargin: Metrics.s } text: root.text; font.pixelSize: Fonts.heading; elide: Text.ElideRight }
    Press {
        id: button
        visible: root.action
        name: root.action
        base: "transparent"
        anchors { right: parent.right; bottom: parent.bottom; bottomMargin: Metrics.s }
        width: visible ? caption.implicitWidth + Metrics.l * 2 : 0
        height: Metrics.module
        onClicked: root.clicked()
        Label { id: caption; anchors.centerIn: parent; text: root.action; color: button.hovered ? Colors.paper : Colors.muted }
    }
}
