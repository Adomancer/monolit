import QtQuick
import qs.services
import qs.theme

Widget {
    id: root
    visible: sample || Media.playing
    Component.onCompleted: if (!sample) Spectrum.users++
    Component.onDestruction: if (!sample) Spectrum.users--
    readonly property var levels: sample ? Spectrum.quiet.map((_, i) => .25 + .6 * Math.abs(Math.sin(i * 1.7))) : Spectrum.levels
    readonly property real pitch: (body.width + gap) / Spectrum.bands
    readonly property int gap: Math.max(Metrics.hair, Math.round(body.width / Spectrum.bands * .3))
    readonly property int step: Metrics.s + Metrics.hair
    Repeater {
        model: Spectrum.bands
        Rectangle {
            required property int index
            readonly property real level: root.levels[index] ?? 0
            x: Math.round(index * root.pitch)
            width: Math.max(1, Math.round(root.pitch - root.gap))
            height: Math.min(parent.height, root.style === "steps" ? Math.max(1, Math.ceil(level * parent.height / root.step)) * root.step - Metrics.hair : Math.max(width, level * parent.height))
            radius: Metrics.roundness > 0 ? Math.min(root.style === "steps" ? Metrics.hair : width, width / 2, height / 2) : 0
            y: parent.height - height
            color: Colors.accent
        }
    }
}
