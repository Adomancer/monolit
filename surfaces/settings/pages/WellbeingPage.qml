import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.surfaces.settings
import qs.theme
import "../../../logic/usage.mjs" as Logic

// Limits per app, and what to do with the history.
Row {
    id: root
    spacing: Metrics.s
    readonly property int half: (width - Metrics.s) / 2
    property bool sure: false
    readonly property var recent: {
        const sum = {};
        for (const day of Logic.week(Usage.data, Usage.today())) for (const a of day.apps) sum[a.id] = (sum[a.id] ?? 0) + a.seconds;
        return sum;
    }
    // Those with a limit, and the ones used most this week.
    readonly property var apps: {
        const limited = Object.keys(Usage.data.limits), often = Object.keys(recent).filter(id => !limited.includes(id)).sort((a, b) => recent[b] - recent[a]);
        return [...limited.sort((a, b) => Usage.nameOf(a).localeCompare(Usage.nameOf(b))), ...often.slice(0, Math.max(0, 8 - limited.length))];
    }
    Component.onCompleted: { Usage.mark(); Usage.lookForSource(); }

    component Section: Column {
        id: section
        property string title
        default property alias content: rows.data
        width: root.half
        Label { leftPadding: Metrics.m; topPadding: Metrics.xs; bottomPadding: Metrics.s; text: section.title; strong: true; color: Colors.muted }
        Column { id: rows; width: parent.width; spacing: Metrics.hair }
    }
    component Button: Press {
        id: button
        property bool loud: false
        base: loud ? Colors.danger : Colors.ink
        width: caption.implicitWidth + Metrics.m * 2
        height: Metrics.module
        radius: Metrics.radiusControl
        opacity: enabled ? 1 : .5
        Label { id: caption; anchors.centerIn: parent; text: button.name; strong: true; color: button.loud ? Colors.ink : Colors.paper }
    }

    Section {
        title: I18n.t("usage.limits")
        CardRow { visible: !root.apps.length; width: root.half; title: I18n.t("usage.empty") }
        Repeater {
            model: ScriptModel { values: root.apps }
            CardRow {
                required property string modelData
                width: root.half
                first: modelData === root.apps[0]
                last: modelData === root.apps[root.apps.length - 1]
                title: Usage.nameOf(modelData)
                hint: I18n.t("usage.thisWeek", Usage.span(root.recent[modelData] ?? 0))
                Stepper {
                    width: Metrics.module * 5
                    name: parent.parent.title
                    options: Logic.LIMITS.map(m => m ? Usage.limitText(m) : I18n.t("usage.noLimit"))
                    index: Math.max(0, Logic.LIMITS.indexOf(Usage.data.limits[modelData] ?? 0))
                    onPicked: i => Usage.setLimit(modelData, Logic.LIMITS[i])
                }
            }
        }
    }
    Section {
        title: I18n.t("usage.history")
        CardRow {
            visible: Usage.available
            width: root.half
            last: false
            title: I18n.t("usage.import")
            hint: Usage.imported >= 0 ? I18n.t("usage.imported", Usage.imported) : I18n.t(Usage.imported === -2 ? "usage.importFailed" : "usage.importHint")
            Button { name: I18n.t("usage.importNow"); enabled: Usage.usable; onClicked: Usage.importOld() }
        }
        CardRow {
            width: root.half
            first: !Usage.available
            title: I18n.t("usage.clear")
            hint: I18n.t(Usage.usable ? "usage.clearHint" : "usage.broken")
            Button {
                name: I18n.t(root.sure ? "usage.sure" : "usage.clearNow")
                loud: root.sure
                enabled: Usage.usable
                onClicked: { if (root.sure) Usage.clear(); root.sure = !root.sure; }
                onActiveFocusChanged: if (!activeFocus) root.sure = false
            }
        }
    }
}
