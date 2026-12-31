import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

// The time, and the date where the bar has a paper block for it. As a stone it is two thirds of
// the panel column and the status one third, so an open panel lines up under them.
BarButton {
    id: root
    readonly property bool wide: Metrics.loose
    readonly property int least: day.implicitWidth + clock.implicitWidth + inset * 2 + Metrics.l
    base: Metrics.pick(Colors.paper, "transparent", Colors.paper)
    tall: wide
    inset: Metrics.pick(Metrics.m, Metrics.cellPad, Metrics.l)
    implicitWidth: wide ? Math.max(Metrics.twoThirds, least) : content.implicitWidth + inset * 2
    name: clock.text
    opens: "today"

    Row {
        id: content
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.wide ? root.implicitWidth - root.inset * 2 - day.implicitWidth - clock.implicitWidth : Metrics.s
        Display { id: day; visible: Metrics.style !== "slabs"; anchors.verticalCenter: parent.verticalCenter; color: root.ink; font.pixelSize: root.wide ? Fonts.large : Fonts.title; text: time.date.toLocaleDateString(I18n.locale, "ddd d") }
        Display { id: clock; anchors.verticalCenter: parent.verticalCenter; color: root.ink; font.pixelSize: Fonts.clock; text: Qt.formatDateTime(time.date, Config.values["clock.format"]) }
    }
    SystemClock { id: time; precision: SystemClock.Minutes }
}
