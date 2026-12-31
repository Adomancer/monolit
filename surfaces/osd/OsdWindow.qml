import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// At one of six places. Carved, it pours out of the edge; otherwise it floats and slides in from the nearest side. Clicks go through it.
PanelWindow {
    id: root
    readonly property bool shown: Osd.showing
    Spot { id: spot; name: Config.values["osd.position"] }
    readonly property int clear: Config.values["bar.visible"] && spot.low === (Config.values["bar.position"] === "bottom") ? Metrics.barZone : 0
    screen: Quickshell.screens.find(s => s.name === Osd.monitor) ?? Quickshell.screens[0]
    anchors { top: !spot.low; bottom: spot.low; left: spot.atLeft; right: spot.atRight }
    margins { top: spot.low ? 0 : root.clear; bottom: spot.low ? root.clear : 0 }
    implicitWidth: Metrics.panel + spot.spill * (spot.centred ? 2 : 1) + (spot.centred ? 0 : Metrics.margin)
    implicitHeight: slab.height + Metrics.margin + spot.spill
    exclusionMode: ExclusionMode.Ignore
    visible: shown || slab.away < 1
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monolit-osd"

    readonly property var content: ({
        volume: {
            label: I18n.t("osd.volume"), icon: Audio.icon,
            value: Audio.muted ? I18n.t("osd.muted") : `${Audio.percent}`,
            fill: Audio.muted ? 0 : Audio.percent / 100, over: Audio.percent > 100 && !Audio.muted
        },
        brightness: { label: I18n.t("osd.brightness"), icon: "sun", value: `${Brightness.percent}`, fill: Brightness.percent / 100 },
        microphone: { label: I18n.t("osd.microphone"), icon: Audio.micMuted ? "microphoneSlash" : "microphone", value: I18n.t(Audio.micMuted ? "osd.off" : "osd.on"), fill: Audio.micMuted ? 0 : 1 },
        capsLock: { label: I18n.t("osd.capsLock"), icon: "capsLock", value: I18n.t(Osd.capsLock ? "osd.on" : "osd.off"), fill: Osd.capsLock ? 1 : 0 }
    })[Osd.kind]

    Item {
        id: slab
        property real away: root.shown ? 0 : 1
        readonly property int pad: Metrics.fused ? Metrics.pad : 0
        Behavior on away { Move { duration: root.shown ? Motion.enter : Motion.exit; leaving: !root.shown } }
        x: spot.x + (Metrics.fused ? 0 : Math.round(away * root.width) * spot.fromX)
        y: spot.y + (Metrics.fused || spot.centred ? Math.round(away * root.height) * (spot.low ? 1 : -1) : 0)
        width: Metrics.panel
        height: Metrics.block + pad * 2
        Loader { anchors.fill: parent; active: Metrics.fused; sourceComponent: Backing { atLeft: spot.atLeft; atBottom: spot.low; centred: spot.centred; shown: slab.height * (1 - slab.away) } }
        ValueBlock {
            x: slab.pad
            y: slab.pad
            width: parent.width - slab.pad * 2
            radius: Metrics.fused ? Metrics.radius : Metrics.radiusSlab
            color: Colors.popup
            value: root.content.value
            label: root.content.label
            icon: root.content.icon
            fill: root.content.fill
            over: root.content.over ?? false
        }
    }
    Watched { name: "osd" }
}
