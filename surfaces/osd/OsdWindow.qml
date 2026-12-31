import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// Carved, it rises from the bottom edge; otherwise it slides in from the right, floating in the corner. Clicks go through it.
PanelWindow {
    id: root
    readonly property bool shown: Osd.showing
    readonly property int spill: Metrics.fused ? Metrics.radiusSlab : Metrics.margin
    screen: Quickshell.screens.find(s => s.name === Osd.monitor) ?? Quickshell.screens[0]
    anchors { right: true; bottom: true }
    implicitWidth: Metrics.panel + Metrics.margin + spill
    implicitHeight: slab.height + Metrics.margin + spill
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
        x: root.spill + (Metrics.fused ? 0 : Math.round(away * root.width))
        y: root.spill + (Metrics.fused ? Math.round(away * height) : 0)
        width: Metrics.panel
        height: Metrics.block + pad * 2
        Loader { anchors.fill: parent; active: Metrics.fused; sourceComponent: Slab { atBottom: true; shown: slab.height * (1 - slab.away) } }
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
}
