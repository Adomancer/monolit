import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

// The time, and the date where the bar has a paper block for it. As a stone it is two thirds of
// the panel column and the status one third, so an open panel lines up under them.
BarButton {
    id: root
    property bool column: true           // as wide as the panel column
    readonly property string format: Config.values["clock.format"]
    readonly property bool wide: Metrics.loose
    readonly property int least: (day.visible ? day.implicitWidth : 0) + clock.implicitWidth + inset * 2 + Metrics.l
    base: Metrics.pick(Colors.paper, "transparent", Colors.paper)
    tall: wide
    inset: Metrics.pick(Metrics.m, Metrics.cellPad, Metrics.l)
    implicitWidth: wide ? Math.max(column ? Metrics.twoThirds : 0, least) : content.implicitWidth + inset * 2
    name: clock.text
    opens: "today"

    Row {
        id: content
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.wide ? root.implicitWidth - root.inset * 2 - day.implicitWidth - clock.implicitWidth : Metrics.s
        Display { id: day; visible: Config.values["bar.date"]; anchors.verticalCenter: parent.verticalCenter; color: root.ink; font.pixelSize: root.wide ? Fonts.large : Fonts.title; text: time.date.toLocaleDateString(I18n.locale, "ddd d") }
        Display { id: clock; anchors.verticalCenter: parent.verticalCenter; color: root.ink; font.pixelSize: Fonts.clock; text: Qt.formatDateTime(time.date, root.format) }
    }
    SystemClock { id: time; precision: root.format.includes("s") ? SystemClock.Seconds : SystemClock.Minutes }
}
