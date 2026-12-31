pragma Singleton
import QtQuick
import Quickshell

// Colours by role. Components never use a hex value directly.
Singleton {
    property color accent: "#ff6b4a"              // set by services/Accent.qml, only for active things
    readonly property color ink: "#0b0b12"        // slabs
    readonly property color inkRaised: "#181823"  // blocks on a slab
    readonly property color paper: "#f4f1f3"      // text and values
    readonly property color muted: "#8d8a9b"
    readonly property color onAccent: ink
    readonly property color danger: "#ff4d4d"
    Behavior on accent { ColorAnimation { duration: Motion.color } }
}
