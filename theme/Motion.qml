pragma Singleton
import QtQuick
import Quickshell

// Fast, hard stop, no overshoot. Nothing may animate continuously: see docs/m0.md.
Singleton {
    property bool reduced: false
    readonly property int enter: reduced ? 0 : 220
    readonly property int exit: reduced ? 0 : 140
    readonly property int page: reduced ? 0 : 180
    readonly property int stretch: reduced ? 0 : 420  // the trailing end of the workspace mark
    readonly property int value: reduced ? 0 : 100
    readonly property int line: reduced ? 0 : 260
    readonly property int color: reduced ? 0 : 160
    readonly property int settle: 120   // wait before acting on a moving selection
    readonly property int hold: 700      // a safeguard, so it ignores `reduced`
    readonly property list<real> easeOut: [.16, 1, .3, 1, 1, 1]
    readonly property list<real> easeIn: [.7, 0, .84, 0, 1, 1]
}
