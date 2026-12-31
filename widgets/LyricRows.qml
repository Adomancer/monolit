import QtQuick
import qs.components
import qs.services
import qs.theme

// The line being sung and the ones around it. Click one to jump there.
Item {
    id: root
    property int inset: 0
    property int row: Metrics.module
    property int tall: Metrics.tile
    property real alignX: 0
    property var lines: Lyrics.lines
    property int index: Lyrics.index
    readonly property int count: Math.max(2, Math.min(7, 1 + Math.floor((height - tall) / row)))
    Repeater {
        model: root.count
        Item {
            id: place
            required property int index
            readonly property int at: root.index + index - 1
            readonly property var line: root.lines[at] ?? null
            readonly property bool current: index === 1
            visible: y + height <= root.height     // no half lines
            width: root.width
            height: current ? root.tall : root.row
            y: index === 0 ? 0 : root.row + (current ? 0 : root.tall + (index - 2) * root.row)
            LyricLine {
                anchors { fill: parent; leftMargin: root.inset; rightMargin: root.inset }
                line: place.line
                active: place.current
                alignX: root.alignX
                alignY: .5
                largest: place.current ? Fonts.hero : Fonts.large
            }
            TapHandler { enabled: !!place.line; onTapped: Lyrics.seek(place.at) }
        }
    }
}
