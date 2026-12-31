import QtQuick
import qs.components
import qs.services
import qs.theme
import "../logic/fit.mjs" as Fit
import "../logic/lyrics.mjs" as Logic
import "../logic/kinetic.mjs" as Kinetic

// One line as big as its box allows. With word times the colour sweeps over each word while it is sung.
Item {
    id: root
    property var line: null          // { text, words? }
    property bool active: false      // the line being sung
    property color sung: Colors.paper
    property color waiting: Colors.muted
    property color current: Colors.accent
    property int largest: Fonts.poster
    property bool fluid: false       // every frame, for lines that are scaled while they move
    property bool running: Media.playing
    property var clock: () => Lyrics.clock()
    property real alignX: 0
    property real alignY: 0
    readonly property bool timed: active && !!line?.words?.length
    readonly property var words: line ? Kinetic.pieces(line) : []
    // Pieces of one word stay together; scripts without spaces may break anywhere.
    readonly property var groups: Kinetic.groups(words)
    readonly property bool spaced: words.some(w => /\s$/.test(w.text))
    readonly property var pieces: words.map(w => metrics.advanceWidth(w.text.trim().toUpperCase()))
    readonly property var widths: groups.map(g => g.reduce((sum, i) => sum + pieces[i], 0))
    readonly property real space: spaced ? 17 : 0       // between words, at size 100
    readonly property real leading: .84
    readonly property real tall: flow.height
    readonly property int size: words.length ? Fit.fit(widths, space, width, height, leading, Fonts.title, largest) : largest
    property real now: 0
    readonly property real over: timed ? words[words.length - 1].end : 0

    function read(): void { now = clock(); }
    onTimedChanged: read()
    onLineChanged: read()
    Connections { target: Media; enabled: root.timed; function onAnchored(): void { root.read(); } }
    readonly property bool sweeping: timed && visible && running && now < over
    FrameAnimation { running: root.sweeping && root.fluid; onTriggered: root.read() }
    // Only while a word is being swept; it stops after the last one.
    Timer { interval: 33; repeat: true; triggeredOnStart: true; running: root.sweeping && !root.fluid; onTriggered: root.read() }

    FontMetrics { id: metrics; font { family: Fonts.display; variableAxes: Fonts.black; weight: Fonts.displayWeight; pixelSize: 100 } } // token-ok: measuring size
    Flow {
        id: flow
        // Every word carries its space, so the last one in a row may stick out by that much.
        width: parent.width + Math.ceil(root.space * root.size / 100) + root.groups.length
        // Rows are laid out from the left; the block as a whole follows the anchor.
        x: Math.round((parent.width - childrenRect.width + root.space * root.size / 100) * root.alignX)
        y: Math.round((parent.height - height) * root.alignY)
        Repeater {
            model: root.groups
            Item {
                id: group
                required property var modelData
                required property int index
                width: Math.ceil((root.widths[index] + root.space) * root.size / 100)
                height: Math.round(root.size * root.leading)
                Row {
                    Repeater {
                        model: group.modelData
                        Item {
                            id: word
                            required property int modelData
                            readonly property var info: root.words[modelData] ?? { text: "", time: 0, end: 0 }
                            readonly property real filled: !root.timed ? 1 : Logic.sung(info, root.now)
                            width: (root.pieces[modelData] ?? 0) * root.size / 100
                            height: group.height
                            component Letters: Display { text: word.info.text.trim(); font.pixelSize: root.size; textFormat: Text.PlainText; renderType: root.fluid ? Text.QtRendering : Text.NativeRendering; y: Math.round((word.height - implicitHeight) / 2) }
                            Letters { color: root.waiting; visible: word.filled < 1 }
                            Item {
                                width: word.filled < 1 ? root.fluid ? word.width * word.filled : Math.round(word.width * word.filled) : Math.ceil(word.width)
                                height: word.height
                                clip: word.filled < 1
                                visible: word.filled > 0
                                Letters { color: root.timed && word.filled < 1 ? root.current : root.active ? root.sung : root.waiting }
                            }
                        }
                    }
                }
            }
        }
    }
}
