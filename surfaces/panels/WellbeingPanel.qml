import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.surfaces.launcher
import qs.theme
import "../../logic/usage.mjs" as Logic

// Screen time: one day giant, the week and the hours as bars, and the apps with their limits.
Page {
    id: root
    readonly property string today: Logic.dayKey(clock.date)
    property string picked                // another day than today
    property string opened                // the app whose limit shows
    readonly property string key: picked || today
    readonly property var week: Logic.week(Usage.data, today)
    readonly property var day: Logic.day(Usage.data, key)
    readonly property real most: Math.max(1, ...week.map(d => d.total))
    readonly property real average: Logic.average(week)
    readonly property var apps: day.apps.slice(0, 8)
    readonly property bool tracking: Config.values["wellbeing.track"]
    SystemClock { id: clock; precision: SystemClock.Hours }
    Component.onCompleted: Usage.mark()

    Stone {
        id: total
        readonly property color ink: Metrics.loose ? Colors.ink : Colors.paper
        color: Metrics.loose ? Colors.paper : Colors.block
        height: Metrics.loose ? Metrics.stone : Metrics.block
        Label {
            id: when
            anchors { left: parent.left; right: mean.left; top: parent.top; leftMargin: Metrics.inset; rightMargin: Metrics.m; topMargin: Metrics.inset }
            text: root.picked && root.picked !== root.today ? Logic.fromKey(root.picked).toLocaleDateString(I18n.locale, "dddd d MMMM") : I18n.t("usage.today")
            strong: true
            elide: Text.ElideRight
            color: total.ink
        }
        Label { id: mean; anchors { right: parent.right; rightMargin: Metrics.inset; top: when.top } text: root.average ? I18n.t("usage.average", Usage.span(root.average)) : ""; color: total.ink }
        GiantText { anchors { left: parent.left; right: parent.right; top: when.bottom; bottom: parent.bottom; margins: Metrics.inset; topMargin: Metrics.m } text: Usage.span(root.day.total); color: total.ink; alignY: 1 }
    }
    Stone {
        id: days
        height: Metrics.block
        Row {
            anchors { fill: parent; margins: Metrics.s }
            Repeater {
                model: root.week
                Press {
                    id: one
                    required property var modelData
                    readonly property bool on: modelData.key === root.key
                    name: `${label.text} ${Usage.span(modelData.total)}`
                    width: parent.width / 7
                    height: parent.height
                    radius: days.inner(Metrics.s)
                    base: "transparent"
                    onClicked: { root.picked = modelData.key === root.today ? "" : modelData.key; root.opened = ""; }
                    Item {
                        id: field
                        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: label.top; topMargin: Metrics.s; bottomMargin: Metrics.xs }
                        Rectangle {
                            anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
                            width: Metrics.l
                            height: one.modelData.total ? Math.max(Metrics.xs, field.height * one.modelData.total / root.most) : Metrics.hair
                            radius: Math.min(Metrics.round(Metrics.s), height / 2)
                            color: one.on ? Colors.accent : one.modelData.total ? Colors.paper : Colors.muted
                        }
                    }
                    Label { id: label; anchors { bottom: parent.bottom; bottomMargin: Metrics.xs; horizontalCenter: parent.horizontalCenter } text: I18n.locale.dayName(Logic.fromKey(one.modelData.key).getDay(), Locale.ShortFormat).slice(0, 3); strong: one.on; font.pixelSize: Fonts.small; color: one.on ? Colors.paper : Colors.muted }
                }
            }
        }
    }
    Stone {
        visible: root.day.total > 0
        height: Metrics.tile
        Item {
            id: hours
            anchors { fill: parent; leftMargin: Metrics.inset; rightMargin: Metrics.inset; topMargin: Metrics.m; bottomMargin: Metrics.s }
            readonly property real pitch: width / 24
            readonly property int floor: height - Fonts.small * 1.5
            Repeater {
                model: 24
                Rectangle {
                    required property int index
                    readonly property real part: root.day.hours[index] / 3600
                    x: Math.round(index * hours.pitch)
                    width: Math.max(1, Math.round(hours.pitch) - Metrics.xs)
                    height: part ? Math.max(Metrics.xs, hours.floor * part) : Metrics.hair
                    y: hours.floor - height
                    radius: Math.min(Metrics.round(Metrics.xs), height / 2)
                    color: part ? Colors.paper : Colors.muted
                }
            }
            Repeater {
                model: [0, 6, 12, 18]
                Label { required property int modelData; x: Math.round(modelData * hours.pitch); anchors.bottom: parent.bottom; text: `${modelData < 10 ? "0" : ""}${modelData}`; font.pixelSize: Fonts.small; color: Colors.muted }
            }
        }
    }
    Group {
        Heading { text: I18n.t("usage.apps"); action: root.tracking ? "" : I18n.t("usage.turnOn"); onClicked: Config.set("wellbeing.track", true) }
        Note { visible: !root.apps.length || !root.tracking; text: I18n.t(!Usage.usable ? "usage.broken" : !root.tracking ? "usage.paused" : "usage.empty") }
        Repeater {
            // Ids as the model, so a tick does not rebuild the rows.
            model: ScriptModel { values: root.apps.map(a => a.id) }
            Column {
                id: entry
                required property string modelData
                readonly property real spent: root.apps.find(a => a.id === modelData)?.seconds ?? 0
                readonly property int limit: Usage.data.limits[modelData] ?? 0
                readonly property bool open: root.opened === modelData
                width: Metrics.inner
                spacing: Metrics.xs
                Press {
                    id: row
                    name: Usage.nameOf(entry.modelData)
                    base: Colors.row
                    width: parent.width
                    height: Metrics.rowTall
                    radius: Math.min(Metrics.radiusRow, height / 2)
                    onClicked: root.opened = entry.open ? "" : entry.modelData
                    Picture { id: image; item: ({ picture: Usage.entry(entry.modelData)?.icon ?? "" }); ink: Colors.paper; size: Metrics.xl; anchors { left: parent.left; leftMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter } }
                    Label { id: title; anchors { left: image.right; leftMargin: Metrics.m; right: time.left; rightMargin: Metrics.m; bottom: parent.verticalCenter } text: row.name; textFormat: Text.PlainText; elide: Text.ElideRight; strong: true }
                    Label { id: time; anchors { right: parent.right; rightMargin: Metrics.rowInset; bottom: title.bottom } text: Usage.span(entry.spent) + (entry.limit ? ` / ${Usage.limitText(entry.limit)}` : ""); color: Colors.muted }
                    Track {
                        anchors { left: title.left; right: time.right; top: parent.verticalCenter; topMargin: Metrics.s }
                        height: Metrics.s
                        radius: Metrics.pill(height)
                        fill: entry.spent / Math.max(1, root.apps[0]?.seconds ?? 1)
                        fillColor: entry.limit && entry.spent >= entry.limit * 60 ? Colors.danger : Colors.paper
                    }
                }
                Stepper {
                    visible: entry.open
                    width: parent.width
                    color: Colors.sunk
                    radius: Math.min(Metrics.radiusRow, height / 2)
                    name: I18n.t("usage.limit")
                    options: Logic.LIMITS.map(m => m ? I18n.t("usage.perDay", Usage.limitText(m)) : I18n.t("usage.noLimit"))
                    index: Math.max(0, Logic.LIMITS.indexOf(entry.limit))
                    onPicked: i => Usage.setLimit(entry.modelData, Logic.LIMITS[i])
                }
            }
        }
    }
}
