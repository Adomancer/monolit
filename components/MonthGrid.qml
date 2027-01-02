import QtQuick
import qs.services
import qs.theme
import "../logic/calendar.mjs" as Calendar

// Weekday names and six weeks, sized to the item.
Grid {
    id: root
    property date month
    property date today
    property color ink: Colors.paper
    property color soft: Colors.muted
    property color mark: Colors.accent
    property color onMark: Colors.accentInk
    readonly property string todayKey: Calendar.key(today)
    property real corner: Metrics.inside(Metrics.radius, Metrics.s)     // of a day
    columns: 7
    Repeater {
        model: 7
        Item { required property int index; width: root.width / 7; height: root.height / 7; Label { anchors.centerIn: parent; text: I18n.locale.dayName((parent.index + 1) % 7, Locale.ShortFormat).slice(0, 3); color: root.soft; font.pixelSize: Fonts.small } }
    }
    Repeater {
        model: Calendar.weeks(root.month.getFullYear(), root.month.getMonth())
        Rectangle {
            required property var modelData
            readonly property bool now: modelData.key === root.todayKey
            width: root.width / 7
            height: root.height / 7
            radius: Math.min(root.corner, height / 2)
            color: now ? root.mark : "transparent"
            Label { anchors.centerIn: parent; text: parent.modelData.day; strong: parent.now; color: parent.now ? root.onMark : parent.modelData.inMonth ? root.ink : root.soft; opacity: parent.modelData.inMonth ? 1 : .5 }
        }
    }
}
