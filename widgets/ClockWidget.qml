import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme
import "../logic/weather.mjs" as Sky

// The time, with the date above it. "status" adds the weather and the battery below, for the lock screen.
Widget {
    id: root
    readonly property string format: Config.values["clock.format"]
    readonly property string time: I18n.time(clock.date, format)
    title: style === "time" ? "" : `${I18n.locale.dayName(clock.date.getDay())}, ${clock.date.getDate()} ${I18n.locale.monthName(clock.date.getMonth())}`
    SystemClock { id: clock; precision: root.format.includes("s") ? SystemClock.Seconds : SystemClock.Minutes }

    // The widest digit, so the time keeps its size and never outgrows the card.
    FontMetrics {
        id: digits
        readonly property string widest: "0123456789".split("").reduce((best, d) => advanceWidth(d) > advanceWidth(best) ? d : best)
        font { family: Fonts.display; variableAxes: Fonts.black; weight: Fonts.displayWeight; pixelSize: Fonts.huge }
    }
    GiantText {
        anchors { fill: parent; bottomMargin: more.visible ? more.height + Metrics.m : 0; topMargin: root.title ? Metrics.xs : 0 }
        text: root.time
        measure: root.time.replace(/\d/g, digits.widest)
        alignX: root.alignX
        alignY: .5
    }
    Row {
        id: more
        // Not `visible` of the facts: that is false as long as this row is.
        visible: root.style === "status" && (!!Weather.now || Power.hasBattery) && parent.height >= Metrics.l + Metrics.m + Metrics.module
        anchors.bottom: parent.bottom
        x: Math.round((parent.width - width) * root.alignX)
        height: Metrics.l
        spacing: Metrics.l
        component Fact: Row {
            property alias icon: icon.name
            property alias text: label.text
            spacing: Metrics.s
            Icon { id: icon; anchors.verticalCenter: parent.verticalCenter }
            Label { id: label; anchors.verticalCenter: parent.verticalCenter; strong: true }
        }
        Fact { id: sky; visible: !!Weather.now; icon: Sky.describe(Weather.now?.code ?? 0).icon; text: `${Weather.now?.temperature ?? ""}°` }
        Fact { id: power; visible: Power.hasBattery; icon: Power.icon; text: `${Power.percent}%` }
    }
    Timer { interval: Weather.problem === "offline" ? 60000 : 31 * 60000; repeat: true; running: root.style === "status" && !root.sample; triggeredOnStart: true; onTriggered: Weather.refresh() }
}
