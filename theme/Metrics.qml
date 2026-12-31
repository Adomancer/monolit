pragma Singleton
import Quickshell

// Sizes for the three styles. Everything that differs between them is a token here:
//   carved  one mass that hangs from the screen edge; panels pour out of the bar
//   slabs   whole slabs that float with a margin around them
//   stones  no slab behind a panel; its blocks float on their own
// Nested corners share a centre: an inner radius is the outer one minus the padding between them.
Singleton {
    property string style: "stones"
    property real scale: 1              // everything
    property real roundness: 1          // corners
    property real barScale: 1           // the bar alone
    readonly property bool fused: style === "carved"
    readonly property bool loose: style === "stones"
    function pick(carved: var, slabs: var, stones: var): var { return fused ? carved : loose ? stones : slabs; }

    function px(v: real): int { return Math.round(v * scale); }
    function round(v: real): int { return Math.round(v * scale * roundness); }
    // The one rule for nested corners: they share a centre, so what lies `gap` inside a corner is rounder by that much less.
    function inside(outer: real, gap: real): real { return outer <= 0 ? 0 : Math.max(Math.min(xs, outer), outer - gap); }
    function pill(height: real): real { return roundness > 0 ? height / 2 : 0; }   // round ends
    function inBar(v: real): int { return Math.round(v * scale * barScale); }

    readonly property int module: px(40)
    readonly property int panel: module * 12
    readonly property int margin: px(pick(0, 12, 12))       // from the screen edge to a shape
    readonly property int pad: px(pick(12, 10, 0))          // from a slab's edge to its blocks
    readonly property int gap: px(pick(6, 8, 12))           // between blocks
    readonly property int desk: px(pick(16, 12, 12))        // from the screen edge or the bar to a widget
    readonly property int groupPad: loose ? s : 0       // from a group's edge to its rows

    // Widths inside a panel.
    readonly property int column: panel - pad * 2
    readonly property int inner: column - groupPad * 2
    readonly property int half: (column - gap) / 2
    readonly property int third: (column - gap * 2) / 3
    readonly property int twoThirds: third * 2 + gap
    readonly property int quarter: (column - gap * 3) / 4

    // From an edge to the text.
    readonly property int inset: px(pick(20, 18, 24))       // in a block
    readonly property int rowInset: inset - groupPad    // in a row

    readonly property int radiusSlab: round(pick(32, 28, 32))
    readonly property int radius: round(pick(20, 18, 32))      // a block
    readonly property int radiusRow: inside(radius, groupPad)
    readonly property int radiusButton: inside(radius, groupPad + s)  // a small button in a block
    readonly property int radiusWindow: Math.round(32 * Math.min(1, roundness))  // the settings window; Hyprland rounds it, see services/Windows.qml

    // The settings window and the editor: rows lie `edge` inside the window, controls `s` inside a row.
    readonly property int edge: px(12)
    readonly property int radiusCard: inside(radiusWindow, edge)
    readonly property int radiusControl: inside(radiusCard, s)
    readonly property int radiusJoint: Math.min(xs, radiusWindow)   // where two rows of one group meet

    readonly property int bar: inBar(pick(48, 44, 44))
    readonly property int barZone: margin + bar         // what windows give up for it
    readonly property int barPad: inBar(4)
    readonly property int cell: bar - barPad * 2        // a button in the bar
    readonly property int cellPad: inBar(10)
    readonly property int radiusBar: Math.round(round(pick(0, 18, 22)) * barScale)
    readonly property int radiusCell: fused ? Math.round(round(12) * barScale) : inside(radiusBar, barPad)

    readonly property int block: px(pick(148, 160, 152))
    readonly property int stone: px(pick(148, 160, 232))    // the one that dominates a panel
    readonly property int tile: px(112)
    readonly property int launch: px(pick(148, 160, 208))   // best match of the launcher
    readonly property int search: px(pick(56, 56, 64))
    readonly property int strip: px(280)
    readonly property int cardPad: px(pick(16, 16, 20))
    readonly property int row: px(56)
    readonly property int rowTall: px(72)
    readonly property int heading: px(pick(72, 72, 56))
    readonly property int track: px(pick(40, 24, 40))       // a level
    readonly property int rowTrack: px(pick(40, 24, 24))    // a level in a row

    readonly property int hair: 2                       // cursors and guides
    readonly property int ring: 3                       // keyboard focus
    readonly property int xs: px(4)
    readonly property int s: px(8)
    readonly property int snug: px(12)
    readonly property int m: px(16)
    readonly property int l: px(24)
    readonly property int xl: px(32)
    readonly property int xxl: px(48)
}
