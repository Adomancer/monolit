import QtQuick
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    Component.onCompleted: SystemInfo.users++
    Component.onDestruction: SystemInfo.users--
    readonly property var parts: [{ name: "CPU", value: SystemInfo.cpu }, { name: "RAM", value: SystemInfo.memory }]
    title: I18n.t("widget.system")
    glyph: "cpu"
    Column {
        anchors.fill: parent
        Repeater {
            model: root.parts.length
            Item {
                id: line
                required property int index
                readonly property var part: root.parts[index]
                width: parent.width
                height: parent.height / 2
                Label { id: name; width: Metrics.xxl; anchors.verticalCenter: parent.verticalCenter; text: line.part.name; strong: true }
                Track { anchors { left: name.right; right: value.left; rightMargin: Metrics.s; verticalCenter: parent.verticalCenter } height: Metrics.m; radius: Metrics.pill(height); color: Colors.inkRaised; fill: line.part.value }
                Label { id: value; width: Metrics.xl; horizontalAlignment: Text.AlignRight; anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: Math.round(line.part.value * 100); strong: true }
            }
        }
    }
}
