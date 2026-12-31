import QtQuick
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    Component.onCompleted: SystemInfo.users++
    Component.onDestruction: SystemInfo.users--
    readonly property var parts: [{ name: "CPU", value: SystemInfo.cpu }, { name: "RAM", value: SystemInfo.memory }]
    Column {
        visible: root.style === "rows"
        anchors.fill: parent
        spacing: Metrics.gap
        Repeater {
            model: root.parts.length
            LevelRow { required property int index; enabled: false; width: root.width; height: (root.height - Metrics.gap) / 2; ground: Colors.ink; name: root.parts[index].name; value: `${Math.round(root.parts[index].value * 100)}`; fill: root.parts[index].value }
        }
    }
    Row {
        visible: root.style === "numbers"
        anchors.fill: parent
        spacing: Metrics.l
        Repeater {
            model: root.parts.length
            Item {
                id: cell
                required property int index
                width: (root.width - Metrics.l) / 2
                height: root.height
                Label { id: name; text: root.parts[cell.index].name; strong: true; color: root.text }
                GiantText { anchors { top: name.bottom; bottom: parent.bottom; left: parent.left; right: parent.right; topMargin: Metrics.s } text: `${Math.round(root.parts[cell.index].value * 100)}`; measure: "00"; color: cell.index ? root.mark : root.text }
            }
        }
    }
}
