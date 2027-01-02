pragma Singleton
import QtQuick
import Quickshell

import "../logic/palettes.mjs" as Logic

// Colours by role. Components never use a hex value directly.
// In the light mode `ink`, the mass, is light and `paper`, the writing on it, is dark.
Singleton {
    property color accent: "#ff6b4a"              // set by services/Look.qml, only for active things
    property string source: "#ff6b4a"             // the accent as it was chosen, before the light mode deepens it
    property string palette: "midnight"
    property bool light: false
    property real opacity: 1                       // of the shapes that lie on the desktop
    readonly property var chosen: Logic.look(palette, light, source)
    readonly property list<string> accents: ["#ff6b4a", "#ffb02e", "#9bd34a", "#3fc9a6", "#4aa8ff", "#a58bff", "#ff7ab8"]
    // Another look with the same accent, for the swatches in the settings.
    function groundOf(name: string): color { return Logic.look(name, light, source).ink; }
    readonly property color ink: chosen.ink
    readonly property color inkRaised: Metrics.pick(chosen.raised, chosen.high, chosen.raised)
    readonly property color ground: Qt.alpha(ink, opacity)
    readonly property color paper: chosen.paper        // text and values
    readonly property color paperSunk: chosen.paperSunk // a track on paper
    readonly property color muted: chosen.muted
    readonly property color accentInk: ink         // on the accent. A name such as "onAccent" would be read as a signal handler and stay black
    readonly property color danger: chosen.danger

    // What a style puts where.
    readonly property color block: Metrics.loose ? ground : inkRaised          // a block of a panel
    readonly property color sunk: Metrics.loose ? inkRaised : ink           // a track or button in a block
    readonly property color row: Metrics.fused ? inkRaised : "transparent"  // a row in a list
    readonly property color popup: Metrics.fused ? inkRaised : ground          // a notification on the desktop

    // Ink or paper, whichever reads better on a colour.
    function on(c: color): color { return (c.hslLightness > .45) === (ink.hslLightness > .5) ? paper : ink; }
    // The same colour under the pointer.
    function lift(c: color): color { return c.a === 0 ? Qt.alpha(paper, .1) : Qt.tint(c, Qt.alpha(on(c), .1)); }
    Behavior on accent { ColorAnimation { duration: Motion.color } }
}
