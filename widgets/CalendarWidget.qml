import QtQuick
import Quickshell
import qs.components
import qs.theme

Widget {
    id: root
    readonly property bool block: style === "block"
    SystemClock { id: clock; precision: SystemClock.Hours }
    Rectangle { anchors.fill: parent; visible: root.block; color: Colors.ink }
    MonthGrid {
        anchors { fill: parent; margins: root.block ? Metrics.s : 0 }
        month: clock.date
        today: clock.date
        ink: root.block ? Colors.paper : root.text
        soft: root.block ? Colors.muted : root.soft
        mark: root.block ? Colors.accent : root.mark
        onMark: root.block || !root.bright ? Colors.onAccent : Colors.paper
    }
}
