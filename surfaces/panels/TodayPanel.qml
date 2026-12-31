import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme
import "../../logic/weather.mjs" as Sky
import "../../logic/usage.mjs" as Usages

Page {
    id: root
    property int shift: 0
    readonly property date first: new Date(clock.date.getFullYear(), clock.date.getMonth() + shift, 1)
    SystemClock { id: clock; precision: SystemClock.Hours; onDateChanged: Weather.refresh() }
    Component.onCompleted: { Weather.refresh(); Usage.mark(); }
    Connections { target: Weather; function onPlaceChanged(): void { Weather.refresh(); } }

    DateHead { date: clock.date }
    Group {
        id: calendar
        solid: true
        readonly property int inside: width - pad * 2
        Row {
            component Arrow: Press { property string icon; radius: calendar.inner(calendar.pad); base: "transparent"; width: calendar.inside / 7; height: Metrics.row; Icon { anchors.centerIn: parent; name: parent.icon } }
            Arrow { name: "previous month"; icon: "caretLeft"; onClicked: root.shift-- }
            Press { name: "this month"; radius: calendar.inner(calendar.pad); base: "transparent"; width: calendar.inside / 7 * 5; height: Metrics.row; onClicked: root.shift = 0; Display { anchors.centerIn: parent; font.pixelSize: Fonts.large; text: `${I18n.locale.standaloneMonthName(root.first.getMonth())} ${root.first.getFullYear()}` } }
            Arrow { name: "next month"; icon: "caretRight"; onClicked: root.shift++ }
        }
        MonthGrid { width: calendar.inside; height: Metrics.module * 7; month: root.first; today: clock.date }
    }
    ListRow {
        visible: Config.values["wellbeing.track"]
        implicitWidth: Metrics.column
        ground: Colors.block
        radius: Math.min(Metrics.radius, height / 2)
        icon: "hourglass"
        name: I18n.t("settings.wellbeing")
        detail: Usage.span(Usages.day(Usage.data, Usages.dayKey(clock.date)).total)
        onClicked: Panels.open("wellbeing")
    }
    Group {
        Heading { text: Weather.shownPlace || I18n.t("weather.title"); action: Weather.place ? I18n.t("weather.change") : ""; onClicked: Config.set("weather.place", "") }
        Field { inside: true; visible: !Weather.place; placeholder: I18n.t("today.place"); onAccepted: t => { if (t.trim()) Config.set("weather.place", t.trim()); } onCancelled: Panels.close() }
        Note { visible: !!Weather.place && !!Weather.problem; text: I18n.t(Weather.problem === "offline" ? "today.offline" : "today.unknownPlace") }
        Stone {
            id: now
            color: Metrics.loose ? "transparent" : Colors.block
            visible: !!Weather.now
            readonly property var sky: Sky.describe(Weather.now?.code ?? 0)
            width: Metrics.inner
            radius: Math.min(Metrics.radiusRow, height / 2)
            height: Metrics.loose ? Metrics.module * 2 : Metrics.tile
            Display { anchors { left: parent.left; leftMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter } text: `${Weather.now?.temperature ?? ""}°`; font.pixelSize: Fonts.hero }
            Label { anchors { right: glyph.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter } text: I18n.t(now.sky.text); strong: true }
            Icon { id: glyph; anchors { right: parent.right; rightMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter } name: now.sky.icon; font.pixelSize: Fonts.heading }
        }
    }
    Row {
        visible: Weather.days.length > 0
        spacing: Metrics.gap
        Repeater {
            model: Weather.days
            Stone {
                id: day
                required property var modelData
                width: Metrics.third
                height: Metrics.tile
                Label { x: Metrics.m; y: Metrics.m; text: I18n.locale.dayName(day.modelData.date.getDay(), Locale.ShortFormat); color: Colors.muted }
                Icon { anchors { right: parent.right; top: parent.top; margins: Metrics.m } name: Sky.describe(day.modelData.code).icon }
                Display { anchors { left: parent.left; bottom: parent.bottom; leftMargin: Metrics.m; bottomMargin: Metrics.s } text: `${day.modelData.max}°`; font.pixelSize: Fonts.large }
                Display { anchors { right: parent.right; bottom: parent.bottom; rightMargin: Metrics.m; bottomMargin: Metrics.s } text: `${day.modelData.min}°`; font.pixelSize: Fonts.large; color: Colors.muted }
            }
        }
    }
}
