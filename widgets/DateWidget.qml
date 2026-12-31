import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    title: I18n.locale.dayName(clock.date.getDay())
    SystemClock { id: clock; precision: SystemClock.Hours }
    GiantText { anchors.fill: parent; text: `${clock.date.getDate()} ${I18n.locale.monthName(clock.date.getMonth())}`; alignX: root.alignX; alignY: .5 }
}
