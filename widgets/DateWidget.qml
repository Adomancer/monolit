import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    SystemClock { id: clock; precision: SystemClock.Hours }
    readonly property bool block: style === "block"
    Rectangle { anchors.fill: parent; visible: root.block; color: Colors.ink }
    Column {
        anchors { fill: parent; margins: root.block ? Metrics.l : 0 }
        spacing: Metrics.m
        GiantText { width: parent.width; height: (parent.height - Metrics.m) / 2; text: I18n.locale.dayName(clock.date.getDay()); alignX: root.alignX; alignY: 1; color: root.block ? Colors.paper : root.text }
        GiantText { width: parent.width; height: (parent.height - Metrics.m) / 2; text: `${clock.date.getDate()} ${I18n.locale.monthName(clock.date.getMonth())}`; alignX: root.alignX; color: root.block ? Colors.accent : root.mark }
    }
}
