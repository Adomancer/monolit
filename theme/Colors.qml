pragma Singleton
import QtQuick
import Quickshell

// Colours by role. Components never use a hex value directly.
Singleton {
    property color accent: "#ff6b4a"              // set by services/Accent.qml, only for active things
    readonly property color ink: "#0b0b12"
    readonly property color inkRaised: Metrics.pick("#181823", "#20202d", "#181823")
    readonly property color paper: "#f4f1f3"      // text and values
    readonly property color paperSunk: "#d3ced4"  // a track on paper
    readonly property color muted: "#8d8a9b"
    readonly property color onAccent: ink
    readonly property color danger: "#ff4d4d"

    // What a style puts where.
    readonly property color block: Metrics.loose ? ink : inkRaised          // a block of a panel
    readonly property color sunk: Metrics.loose ? inkRaised : ink           // a track or button in a block
    readonly property color row: Metrics.fused ? inkRaised : "transparent"  // a row in a list
    readonly property color popup: Metrics.fused ? inkRaised : ink          // a notification on the desktop

    // The same colour under the pointer.
    function lift(c: color): color { return c.a === 0 ? Qt.alpha(paper, .1) : Qt.tint(c, Qt.alpha(c.hslLightness > .5 ? ink : paper, .1)); }
    Behavior on accent { ColorAnimation { duration: Motion.color } }
}
