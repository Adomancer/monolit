import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme
import "../../logic/calendar.mjs" as Calendar
import "../../logic/weather.mjs" as Sky

Page {
    id: root
    property int shift: 0
    readonly property date first: new Date(clock.date.getFullYear(), clock.date.getMonth() + shift, 1)
    readonly property string todayKey: Calendar.key(clock.date)
    readonly property int cell: Metrics.panel / 7
    SystemClock { id: clock; precision: SystemClock.Hours; onDateChanged: Weather.refresh() }
    Component.onCompleted: Weather.refresh()
    Connections { target: Weather; function onPlaceChanged(): void { Weather.refresh(); } }

    Item {
        width: Metrics.panel
        height: Metrics.module * 5
        Display { id: weekday; x: Metrics.l; y: Metrics.m; text: I18n.locale.dayName(clock.date.getDay()); font.pixelSize: Fonts.heading }
        Display { x: Metrics.l; anchors.bottom: parent.bottom; text: clock.date.getDate(); font.pixelSize: Fonts.huge; color: Colors.accent }
        Display { anchors { right: parent.right; rightMargin: Metrics.l; bottom: parent.bottom; bottomMargin: Metrics.l } text: I18n.locale.monthName(clock.date.getMonth()); font.pixelSize: Fonts.heading }
    }
    Row {
        Press { name: "previous month"; base: "transparent"; width: Metrics.module * 2; height: Metrics.row; onClicked: root.shift--; Icon { anchors.centerIn: parent; name: "caretLeft" } }
        Press { name: "this month"; base: "transparent"; width: Metrics.module * 8; height: Metrics.row; onClicked: root.shift = 0; Label { anchors.centerIn: parent; strong: true; text: `${I18n.locale.standaloneMonthName(root.first.getMonth())} ${root.first.getFullYear()}` } }
        Press { name: "next month"; base: "transparent"; width: Metrics.module * 2; height: Metrics.row; onClicked: root.shift++; Icon { anchors.centerIn: parent; name: "caretRight" } }
    }
    Grid {
        columns: 7
        Repeater {
            model: 7
            Label { required property int index; width: root.cell; height: Metrics.xl; horizontalAlignment: Text.AlignHCenter; text: I18n.locale.dayName((index + 1) % 7, Locale.ShortFormat).slice(0, 3); color: Colors.muted; font.pixelSize: Fonts.small }
        }
        Repeater {
            model: Calendar.weeks(root.first.getFullYear(), root.first.getMonth())
            Rectangle {
                required property var modelData
                readonly property bool today: modelData.key === root.todayKey
                width: root.cell
                height: Metrics.module
                color: today ? Colors.accent : "transparent"
                Label { anchors.centerIn: parent; text: parent.modelData.day; strong: parent.today; color: parent.today ? Colors.onAccent : parent.modelData.inMonth ? Colors.paper : Colors.muted; opacity: parent.modelData.inMonth ? 1 : .5 }
            }
        }
    }
    Heading { text: Weather.shownPlace || I18n.t("weather.title"); action: Weather.place ? I18n.t("weather.change") : ""; onClicked: Config.set("weather.place", "") }
    Field { visible: !Weather.place; placeholder: I18n.t("today.place"); onAccepted: t => { if (t.trim()) Config.set("weather.place", t.trim()); } onCancelled: Panels.close() }
    Note { visible: !!Weather.place && !!Weather.problem; text: I18n.t(Weather.problem === "offline" ? "today.offline" : "today.unknownPlace") }
    Rectangle {
        id: now
        visible: !!Weather.now
        readonly property var sky: Sky.describe(Weather.now?.code ?? 0)
        width: Metrics.panel
        height: Metrics.tile
        color: Colors.inkRaised
        Display { anchors { left: parent.left; leftMargin: Metrics.l; verticalCenter: parent.verticalCenter } text: `${Weather.now?.temperature ?? ""}°`; font.pixelSize: Fonts.hero }
        Label { anchors { right: glyph.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter } text: I18n.t(now.sky.text) }
        Icon { id: glyph; anchors { right: parent.right; rightMargin: Metrics.l; verticalCenter: parent.verticalCenter } name: now.sky.icon; font.pixelSize: Fonts.heading }
    }
    Row {
        spacing: Metrics.gap
        Repeater {
            model: Weather.days
            Rectangle {
                id: day
                required property var modelData
                width: (Metrics.panel - Metrics.gap * 2) / 3
                height: Metrics.tile
                color: Colors.inkRaised
                Label { x: Metrics.m; y: Metrics.m; text: I18n.locale.dayName(day.modelData.date.getDay()); color: Colors.muted }
                Icon { anchors { right: parent.right; top: parent.top; margins: Metrics.m } name: Sky.describe(day.modelData.code).icon }
                Label { anchors { left: parent.left; bottom: parent.bottom; margins: Metrics.m } text: `${day.modelData.max}° / ${day.modelData.min}°`; strong: true }
            }
        }
    }
}
