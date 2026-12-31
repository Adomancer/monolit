import QtQuick
import qs.services
import qs.theme

Widget {
    id: root
    visible: sample || Media.playing
    Component.onCompleted: if (!sample) Spectrum.users++
    Component.onDestruction: if (!sample) Spectrum.users--
    readonly property var levels: sample ? Spectrum.quiet.map((_, i) => .25 + .6 * Math.abs(Math.sin(i * 1.7))) : Spectrum.levels
    readonly property real pitch: (width + Metrics.hair) / Spectrum.bands
    Repeater {
        model: Spectrum.bands
        Rectangle {
            required property int index
            readonly property real level: root.levels[index] ?? 0
            x: Math.round(index * root.pitch)
            width: Math.max(1, Math.round(root.pitch - Metrics.hair))
            height: root.style === "steps" ? Math.max(1, Math.ceil(level * root.height / (Metrics.s + Metrics.hair))) * (Metrics.s + Metrics.hair) - Metrics.hair : Math.max(Metrics.hair, level * root.height)
            y: root.height - height
            color: root.style === "steps" ? root.mark : root.text
        }
    }
}
