pragma Singleton
import QtQuick
import Quickshell

// Colours by role. Components never use a hex value directly.
Singleton {
    property color accent: "#ff6b4a"              // set by services/Accent.qml, only for active things
    property string palette: "midnight"
    property real opacity: 1                       // of the shapes that lie on the desktop
    // The black mass, a step up from it, one more step, and quiet text.
    readonly property var palettes: ({
        midnight: ["#0b0b12", "#181823", "#20202d", "#8d8a9b"],
        black: ["#000000", "#141414", "#1d1d1d", "#8c8c8c"],
        graphite: ["#17181a", "#25272a", "#2d3033", "#9c9ea3"],
        forest: ["#0a120d", "#15211a", "#1d2c23", "#87988d"],
        wine: ["#150a0f", "#26141b", "#301b24", "#a28c94"],
        ocean: ["#08111a", "#13212e", "#1a2b3b", "#8797a8"],
        wallpaper: tinted(accent)
    })
    readonly property var chosen: palettes[palette] ?? palettes.midnight
    readonly property list<string> accents: ["#ff6b4a", "#ffb02e", "#9bd34a", "#3fc9a6", "#4aa8ff", "#a58bff", "#ff7ab8"]
    function tinted(c: color): var {
        const hue = Math.max(0, c.hslHue), full = Math.min(1, c.hslSaturation * 1.5);
        return [[.32, .05], [.26, .11], [.24, .145], [.1, .6]].map(([s, l]) => Qt.hsla(hue, s * full, l, 1));
    }
    readonly property color ink: chosen[0]
    readonly property color inkRaised: Metrics.pick(chosen[1], chosen[2], chosen[1])
    readonly property color ground: Qt.alpha(ink, opacity)
    readonly property color paper: "#f4f1f3"      // text and values
    readonly property color paperSunk: "#d3ced4"  // a track on paper
    readonly property color muted: chosen[3]
    readonly property color onAccent: ink
    readonly property color danger: "#ff4d4d"

    // What a style puts where.
    readonly property color block: Metrics.loose ? ground : inkRaised          // a block of a panel
    readonly property color sunk: Metrics.loose ? inkRaised : ink           // a track or button in a block
    readonly property color row: Metrics.fused ? inkRaised : "transparent"  // a row in a list
    readonly property color popup: Metrics.fused ? inkRaised : ground          // a notification on the desktop

    // The same colour under the pointer.
    function lift(c: color): color { return c.a === 0 ? Qt.alpha(paper, .1) : Qt.tint(c, Qt.alpha(c.hslLightness > .5 ? ink : paper, .1)); }
    Behavior on accent { ColorAnimation { duration: Motion.color } }
}
