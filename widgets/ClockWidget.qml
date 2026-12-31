import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    readonly property string time: Qt.formatDateTime(clock.date, Config.values["clock.format"])
    SystemClock { id: clock; precision: Config.values["clock.format"].includes("s") ? SystemClock.Seconds : SystemClock.Minutes }

    Rectangle { anchors.fill: parent; visible: root.style === "block"; color: Colors.paper }
    GiantText {
        visible: root.style !== "stack"
        anchors { fill: parent; margins: root.style === "block" ? Metrics.l : 0 }
        text: root.time
        measure: root.time.replace(/\d/g, "0")
        color: root.style === "block" ? Colors.ink : root.text
        alignX: root.style === "block" ? .5 : root.alignX
        alignY: root.style === "block" ? .5 : root.alignY
    }
    Column {
        visible: root.style === "stack"
        anchors.fill: parent
        spacing: Metrics.m
        Repeater {
            model: root.time.split(/[^\d]+/).filter(p => p).slice(0, 2)
            GiantText { required property string modelData; required property int index; width: root.width; height: (root.height - Metrics.m) / 2; text: modelData; measure: "00"; alignX: root.alignX; color: index ? root.mark : root.text }
        }
    }
}
