import QtQuick
import qs.theme

// What every widget gets. Bare styles draw on the wallpaper and pick their colours from it.
Item {
    property var info: ({ style: "", options: {}, anchor: "top-left" })
    property bool bright: false       // the wallpaper behind is bright
    property bool locked: false       // on the lock screen
    property bool sample: false       // in the editor: show something even without data
    readonly property string style: info.style
    readonly property color text: bright ? Colors.ink : Colors.paper
    readonly property color soft: Qt.alpha(text, bright ? .5 : .4)
    readonly property color mark: bright ? Qt.darker(Colors.accent, 2.2) : Colors.accent
    readonly property real alignX: info.anchor.endsWith("right") ? 1 : info.anchor.endsWith("center") ? .5 : 0
    readonly property real alignY: info.anchor.startsWith("bottom") ? 1 : info.anchor.startsWith("middle") ? .5 : 0
}
