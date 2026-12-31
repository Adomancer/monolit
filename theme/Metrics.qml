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
    function inBar(v: real): int { return Math.round(v * scale * barScale); }

    readonly property int module: px(40)
    readonly property int panel: module * 12
    readonly property int margin: px(pick(0, 12, 12))       // from the screen edge to a shape
    readonly property int pad: px(pick(12, 10, 0))          // from a slab's edge to its blocks
    readonly property int gap: px(pick(6, 8, 12))           // between blocks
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
    readonly property int radiusRow: Math.max(0, radius - groupPad)
    readonly property int radiusInner: round(pick(12, 8, 24))  // anything inset in a block
    readonly property int radiusSmall: round(pick(12, 8, 16))

    readonly property int bar: inBar(pick(56, 48, 44))
    readonly property int barZone: margin + bar         // what windows give up for it
    readonly property int barPad: inBar(pick(8, 6, 4))
    readonly property int cell: bar - barPad * 2        // a button in the bar
    readonly property int cellPad: inBar(pick(12, 10, 8))
    readonly property int radiusBar: Math.round(round(pick(0, 18, 22)) * barScale)
    readonly property int radiusCell: Math.round(round(pick(12, 12, 18)) * barScale)

    readonly property int block: px(pick(148, 160, 152))
    readonly property int stone: px(pick(148, 160, 232))    // the one that dominates a panel
    readonly property int tile: px(112)
    readonly property int launch: px(pick(148, 160, 208))   // best match of the launcher
    readonly property int search: px(pick(56, 56, 64))
    readonly property int strip: px(280)
    readonly property int row: px(56)
    readonly property int heading: px(pick(72, 72, 56))
    readonly property int track: px(pick(40, 24, 40))       // a level
    readonly property int rowTrack: px(pick(40, 24, 24))    // a level in a row

    readonly property int hair: 2                       // cursors and guides
    readonly property int ring: 3                       // keyboard focus
    readonly property int xs: px(4)
    readonly property int s: px(8)
    readonly property int m: px(16)
    readonly property int l: px(24)
    readonly property int xl: px(32)
    readonly property int xxl: px(48)
}
