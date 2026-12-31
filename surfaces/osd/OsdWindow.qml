import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// Slides in from the right edge at the bottom corner. Clicks go through it.
PanelWindow {
    id: root
    readonly property bool shown: Osd.showing
    screen: Quickshell.screens.find(s => s.name === Osd.monitor) ?? Quickshell.screens[0]
    anchors { right: true; bottom: true }
    implicitWidth: Metrics.panel
    implicitHeight: Metrics.block
    exclusionMode: ExclusionMode.Ignore
    visible: shown || block.x < width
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

    ValueBlock {
        id: block
        x: root.shown ? 0 : width
        Behavior on x { Move { duration: root.shown ? Motion.enter : Motion.exit; leaving: !root.shown } }
        value: root.content.value
        label: root.content.label
        icon: root.content.icon
        fill: root.content.fill
        fillColor: root.content.over ? Colors.accent : Colors.paper
    }
}
