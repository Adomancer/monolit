import QtQuick
import qs.components
import qs.theme
import "../logic/fit.mjs" as Fit

// One line as big as its box allows. Each word fills in 100 ms when it is sung, then rests.
Item {
    id: root
    property var words: []           // [{ text, start, end }]
    property bool timed: false       // word times are real
    property real now: 0
    property color sung
    property color waiting
    property color active
    property int largest: Fonts.poster
    property real alignX: 0
    property real alignY: 0
    readonly property var widths: words.map(w => metrics.advanceWidth(w.text.toUpperCase()))
    readonly property int size: words.length ? Fit.fit(widths, space, width, height, leading, Fonts.title, largest) : largest
    readonly property real leading: .84
    readonly property real space: 17   // between words, at size 100

    FontMetrics { id: metrics; font { family: Fonts.display; variableAxes: Fonts.black; weight: Fonts.displayWeight; pixelSize: 100 } } // token-ok: measuring size
    Flow {
        id: flow
        // Every word carries its space, so the last one in a row may stick out by that much.
        width: parent.width + Math.ceil(root.space * root.size / 100) + root.words.length
        // Rows are laid out from the left; the block as a whole follows the anchor.
        x: Math.round((parent.width - childrenRect.width + root.space * root.size / 100) * root.alignX)
        y: Math.round((parent.height - height) * root.alignY)
        spacing: 0
        Repeater {
            model: root.words
            Item {
                id: word
                required property var modelData
                required property int index
                readonly property bool begun: !root.timed || root.now >= modelData.start
                readonly property bool current: root.timed && begun && root.now < modelData.end
                property real filled: begun ? 1 : 0
                Behavior on filled { enabled: root.timed; Move { duration: Motion.value } }
                width: Math.ceil((root.widths[index] + root.space) * root.size / 100)
                height: Math.round(root.size * root.leading)
                component Letters: Display { text: word.modelData.text; font.pixelSize: root.size; textFormat: Text.PlainText; y: Math.round((word.height - implicitHeight) / 2) }
                Letters { color: root.waiting; visible: word.filled < 1 }
                Item {
                    width: Math.round(word.width * word.filled)
                    height: word.height
                    clip: word.filled < 1
                    Letters { color: word.current ? root.active : root.sung }
                }
            }
        }
    }
}
