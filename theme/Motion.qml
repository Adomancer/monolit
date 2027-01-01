pragma Singleton
import QtQuick
import Quickshell

// Fast, hard stop, no overshoot. Nothing may animate continuously: that would keep the GPU awake.
// The exception is the animated lyrics, and only while something is being sung.
Singleton {
    property bool reduced: false
    property real speed: 1
    function ms(v: int): int { return reduced ? 0 : Math.round(v / speed); }
    readonly property int enter: ms(220)
    readonly property int exit: ms(140)
    readonly property int page: ms(180)
    readonly property int stretch: ms(420)  // the trailing end of the workspace mark
    readonly property int value: ms(100)
    readonly property int line: ms(260)
    readonly property int color: ms(160)
    // The animated lyrics move on springs: [speed, damping]. Below 1 they swing past their goal a little.
    readonly property var push: [17 * speed, .68]       // a block makes room
    readonly property var arrive: [23 * speed, .74]     // something comes in
    readonly property var leave: [26 * speed, .95]      // something goes
    readonly property var stack: [12 * speed, .8]       // the pile moves up
    readonly property real stagger: .022 / speed        // seconds between neighbours
    readonly property int settle: 120   // wait before acting on a moving selection
    readonly property int hold: 700      // a safeguard, so it ignores `reduced`
    readonly property list<real> easeOut: [.16, 1, .3, 1, 1, 1]
    readonly property list<real> easeIn: [.7, 0, .84, 0, 1, 1]
}
