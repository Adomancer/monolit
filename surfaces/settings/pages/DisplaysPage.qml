import QtQuick
import qs.components
import qs.services
import qs.surfaces.settings
import qs.theme
import "../../../logic/displays.mjs" as Logic

// What each monitor shows. Nothing changes until Apply; then KeepDisplay asks whether it may stay.
Column {
    id: root
    spacing: Metrics.gap
    Component.onCompleted: Displays.read()

    component Act: Press {
        id: act
        property bool main: false
        width: caption.implicitWidth + Metrics.m * 2
        height: Metrics.module
        radius: Metrics.radiusControl
        base: main ? Colors.accent : Colors.ink
        Label { id: caption; anchors.centerIn: parent; text: act.name; strong: true; color: act.main ? Colors.accentInk : Colors.paper }
    }
    Label { width: parent.width; leftPadding: Metrics.m; visible: !Displays.usable; text: I18n.t("displays.broken"); wrapMode: Text.Wrap; color: Colors.danger }

    Repeater {
        // Names as the model, so reading the monitors again does not drop a draft.
        model: Displays.monitors.length
        Column {
            id: one
            required property int index
            readonly property var monitor: Displays.monitors[index] ?? { name: "", about: "", modes: [], now: { w: 1, h: 1, hz: 1, scale: 1, turn: 0, place: "auto" } }
            readonly property var base: Object.assign({}, monitor.now, { place: Displays.saved[monitor.name]?.place ?? "auto" })
            property var draft: null
            readonly property var shown: Displays.pending?.name === monitor.name ? Displays.pending.want : draft ?? base
            readonly property bool waiting: Displays.pending?.name === monitor.name
            readonly property bool differs: !waiting && !!draft && !Logic.same(draft, base)
            readonly property var sizes: Logic.sizes(monitor.modes)
            readonly property var rates: Logic.rates(monitor.modes, shown.w, shown.h)
            readonly property var scales: Logic.scales(shown.w, shown.h)
            readonly property var places: ["auto", ...Logic.PLACES]
            readonly property var looks: Logic.logical(shown)
            function edit(change: var): void { if (!Displays.pending) draft = Object.assign({}, shown, change); }
            width: root.width
            spacing: Metrics.hair
            // The answer came: show what the monitor really does.
            onWaitingChanged: if (!waiting) draft = null

            Label { width: parent.width; leftPadding: Metrics.m; topPadding: Metrics.xs; bottomPadding: Metrics.s; text: one.monitor.about === one.monitor.name ? one.monitor.name : `${one.monitor.name}, ${one.monitor.about}`; textFormat: Text.PlainText; elide: Text.ElideRight; strong: true; color: Colors.muted }
            CardRow {
                width: parent.width; last: false
                title: I18n.t("displays.resolution")
                Stepper { name: parent.parent.title; enabled: !Displays.pending; options: one.sizes.map(s => `${s.w} × ${s.h}`); index: one.sizes.findIndex(s => s.w === one.shown.w && s.h === one.shown.h); onPicked: i => one.edit(Logic.resize(one.shown, one.monitor.modes, one.sizes[i].w, one.sizes[i].h)) }
            }
            CardRow {
                width: parent.width; first: false; last: false
                title: I18n.t("displays.rate")
                Stepper { name: parent.parent.title; enabled: !Displays.pending; options: one.rates.map(r => `${r} Hz`); index: Logic.nearest(one.rates, one.shown.hz); onPicked: i => one.edit({ hz: one.rates[i] }) }
            }
            CardRow {
                width: parent.width; first: false; last: false
                title: I18n.t("displays.scale")
                hint: I18n.t("displays.looks", `${one.looks[0]} × ${one.looks[1]}`)
                Stepper { name: parent.parent.title; enabled: !Displays.pending; options: one.scales.map(s => `${Math.round(s * 100)}%`); index: Logic.nearest(one.scales, one.shown.scale); onPicked: i => one.edit({ scale: one.scales[i] }) }
            }
            CardRow {
                width: parent.width; first: false; last: !where.visible
                title: I18n.t("displays.turn")
                Stepper { name: parent.parent.title; enabled: !Displays.pending; options: [I18n.t("displays.upright"), "90°", "180°", "270°"]; index: one.shown.turn % 4; onPicked: i => one.edit({ turn: i }) }
            }
            CardRow {
                id: where
                visible: Displays.monitors.length > 1
                width: parent.width; first: false
                title: I18n.t("displays.place")
                hint: I18n.t("displays.placeHint")
                Stepper { name: where.title; enabled: !Displays.pending; options: one.places.map(p => I18n.t(`displays.${p}`)); index: Math.max(0, one.places.indexOf(one.shown.place)); onPicked: i => one.edit({ place: one.places[i] }) }
            }

            Item { width: 1; height: Metrics.s; visible: answer.visible }
            CardRow {
                id: answer
                width: parent.width
                visible: !one.waiting && (one.differs || !!Displays.saved[one.monitor.name])
                title: one.differs ? I18n.t("displays.changed") : I18n.t("displays.saved")
                hint: one.differs ? I18n.t("displays.changedHint") : I18n.t("displays.savedHint")
                Row {
                    spacing: Metrics.s
                    Act { visible: one.differs; name: I18n.t("editor.cancel"); onClicked: one.draft = null }
                    Act { visible: one.differs; main: true; name: I18n.t("displays.apply"); onClicked: Displays.apply(one.monitor.name, one.draft) }
                    Act { visible: !one.differs; name: I18n.t("displays.forget"); onClicked: Displays.forget(one.monitor.name) }
                }
            }
        }
    }
}
