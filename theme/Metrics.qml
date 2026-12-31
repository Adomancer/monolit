pragma Singleton
import Quickshell

// Sizes for the three styles. Everything that differs between them is a token here:
//   carved  one mass that hangs from the screen edge; panels pour out of the bar
//   slabs   whole slabs that float with a margin around them
//   stones  no slab behind a panel; its blocks float on their own
// Nested corners share a centre: an inner radius is the outer one minus the padding between them.
Singleton {
    property string style: "stones"
    readonly property bool fused: style === "carved"
    readonly property bool loose: style === "stones"
    function pick(carved: var, slabs: var, stones: var): var { return fused ? carved : loose ? stones : slabs; }

    readonly property int module: 40
    readonly property int panel: module * 12
    readonly property int margin: pick(0, 12, 12)       // from the screen edge to a shape
    readonly property int pad: pick(12, 10, 0)          // from a slab's edge to its blocks
    readonly property int gap: pick(6, 8, 12)           // between blocks
    readonly property int groupPad: loose ? s : 0       // from a group's edge to its rows

    // Widths inside a panel.
    readonly property int column: panel - pad * 2
    readonly property int inner: column - groupPad * 2
    readonly property int half: (column - gap) / 2
    readonly property int third: (column - gap * 2) / 3
    readonly property int twoThirds: third * 2 + gap
    readonly property int quarter: (column - gap * 3) / 4

    // From an edge to the text.
    readonly property int inset: pick(20, 18, 24)       // in a block
    readonly property int rowInset: inset - groupPad    // in a row

    readonly property int radiusSlab: pick(32, 28, 32)
    readonly property int radius: pick(20, 18, 32)      // a block
    readonly property int radiusRow: radius - groupPad
    readonly property int radiusInner: pick(12, 8, 24)  // anything inset in a block
    readonly property int radiusSmall: pick(12, 8, 16)

    readonly property int bar: pick(56, 48, 44)
    readonly property int barZone: margin + bar         // what windows give up for it
    readonly property int barPad: pick(8, 6, 4)
    readonly property int cell: bar - barPad * 2        // a button in the bar
    readonly property int cellPad: pick(12, 10, 8)
    readonly property int radiusBar: pick(0, 18, 22)
    readonly property int radiusCell: pick(12, 12, 18)

    readonly property int block: pick(148, 160, 152)
    readonly property int stone: pick(148, 160, 232)    // the one that dominates a panel
    readonly property int tile: 112
    readonly property int launch: pick(148, 160, 208)   // best match of the launcher
    readonly property int search: pick(56, 56, 64)
    readonly property int strip: 280
    readonly property int row: 56
    readonly property int heading: pick(72, 72, 56)
    readonly property int track: pick(40, 24, 40)       // a level
    readonly property int rowTrack: pick(40, 24, 24)    // a level in a row

    readonly property int hair: 2                       // cursors and guides
    readonly property int ring: 3                       // keyboard focus
    readonly property int xs: 4
    readonly property int s: 8
    readonly property int m: 16
    readonly property int l: 24
    readonly property int xl: 32
    readonly property int xxl: 48
}
