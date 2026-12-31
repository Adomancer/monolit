import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    title: `${I18n.locale.standaloneMonthName(clock.date.getMonth())} ${clock.date.getFullYear()}`
    SystemClock { id: clock; precision: SystemClock.Hours }
    MonthGrid { anchors.fill: parent; month: clock.date; today: clock.date; corner: root.inner(root.pad) }
}
