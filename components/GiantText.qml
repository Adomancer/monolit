import QtQuick
import qs.theme

// One word or number whose letters, not its line box, fill the given area.
Item {
    id: root
    property string text
    property string measure: text       // measured instead of `text`, so a clock keeps its size
    property color color: Colors.paper
    property real alignX: 0
    property real alignY: 0
    readonly property int base: Fonts.huge
    readonly property real scaling: box.width > 0 ? Math.min(width / Math.max(box.width, own.tightBoundingRect.width), height / box.height) : 0
    readonly property rect box: metrics.tightBoundingRect
    readonly property real drawnWidth: own.tightBoundingRect.width * scaling
    readonly property real drawnHeight: box.height * scaling

    TextMetrics { id: metrics; text: root.measure.toUpperCase(); font { family: Fonts.display; variableAxes: Fonts.black; weight: Fonts.displayWeight; pixelSize: root.base } }
    TextMetrics { id: own; text: root.text.toUpperCase(); font: metrics.font }
    Display {
        text: root.text
        color: root.color
        font.pixelSize: Math.max(1, Math.floor(root.base * root.scaling))
        x: Math.round((root.width - root.drawnWidth) * root.alignX - own.tightBoundingRect.x * root.scaling)
        y: Math.round((root.height - root.drawnHeight) * root.alignY - root.box.y * root.scaling - baselineOffset)
        textFormat: Text.PlainText
    }
}
