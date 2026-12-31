import QtQuick
import qs.theme

// A giant value and its level. Carved, the number lies in the level; otherwise it stands above it.
// The dominant one of a panel is paper and taller where blocks stand on their own.
Stone {
    id: root
    property string value
    property string label
    property string icon
    property real fill: 0
    property bool over: false            // louder than 100 %
    property bool dominant: false
    property bool interactive: false
    readonly property bool big: dominant && Metrics.loose
    readonly property color ink: big ? Colors.ink : Colors.paper
    readonly property color fillColor: over ? Colors.accent : ink
    signal moved(fraction: real)
    signal stepped(delta: int)
    property real shown: fill
    Behavior on shown { Move { duration: Motion.value } }

    color: big ? Colors.paper : Colors.block
    implicitHeight: big ? Metrics.stone : Metrics.block
    Accessible.role: Accessible.ProgressBar
    Accessible.name: `${label} ${value}`

    Loader { id: body; anchors.fill: parent; sourceComponent: Metrics.fused ? recessed : standing }
    Component {
        id: recessed
        Item {
            readonly property Item level: hollow
            Recess { id: hollow; x: Metrics.s; y: Metrics.s; width: parent.width - Metrics.third - Metrics.s; height: parent.height - Metrics.s * 2; text: root.value; fill: root.shown; fillColor: root.fillColor }
            Icon { anchors { left: hollow.right; leftMargin: Metrics.m; top: parent.top; topMargin: Metrics.m } name: root.icon; font.pixelSize: Fonts.large }
            Display { anchors { left: hollow.right; right: parent.right; bottom: parent.bottom; margins: Metrics.m } text: root.label; textFormat: Text.PlainText; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight }
        }
    }
    Component {
        id: standing
        Item {
            readonly property Item level: track
            readonly property bool stacked: root.big || !Metrics.loose    // the label has room under the icon
            GiantText {
                id: number
                anchors { left: parent.left; right: name.left; top: parent.top; bottom: track.top; margins: Metrics.inset }
                text: root.value
                color: root.ink
                alignY: .5
            }
            Icon { id: glyph; anchors { right: parent.right; top: parent.top; rightMargin: Metrics.inset; topMargin: Metrics.inset } name: root.icon; color: root.ink; font.pixelSize: Fonts.large }
            Label {
                id: name
                anchors { right: parent.right; rightMargin: parent.stacked ? Metrics.inset : Metrics.inset + glyph.width + Metrics.m; bottom: parent.stacked ? track.top : glyph.bottom; bottomMargin: parent.stacked ? Metrics.inset : Metrics.xs }
                width: Math.min(implicitWidth, Metrics.third)
                text: root.label
                textFormat: Text.PlainText
                elide: Text.ElideRight
                strong: true
                color: root.ink
            }
            Track {
                id: track
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: Metrics.loose ? Metrics.gap : Metrics.pad }
                color: root.big ? Colors.paperSunk : Qt.colorEqual(root.color, Colors.sunk) ? Colors.inkRaised : Colors.sunk
                around: root.radius
                fill: root.shown
                fillColor: root.fillColor
            }
        }
    }
    LevelInput {
        id: input
        readonly property Item level: body.item?.level ?? null
        visible: root.interactive
        x: level?.x ?? 0
        width: level?.width ?? 0
        height: parent.height
        inset: (level?.least ?? 0) / 2
        onMoved: f => root.moved(f)
        onStepped: d => root.stepped(d)
    }
    FocusRing { visible: input.ringed }
}
