import QtQuick
import qs.components
import qs.theme

// The card every widget is drawn on: one corner, one padding, and the same small title.
Stone {
    id: root
    property var info: ({ style: "", options: {}, anchor: "top-left" })
    property bool locked: false       // on the lock screen
    property bool sample: false       // in the editor: show something even without data
    property bool bare: false         // drawn straight on the wallpaper, without the card
    property string title
    property string glyph             // an icon at the end of the title
    property int pad: Metrics.cardPad
    property color tone: Colors.paper
    property color quiet: Colors.muted
    readonly property string style: info.style
    readonly property bool centred: info.anchor.endsWith("center")
    readonly property real alignX: centred ? .5 : 0
    default property alias content: body.data
    readonly property alias body: body
    color: bare ? "transparent" : Colors.ground
    radius: Math.min(Metrics.radiusSlab, height / 2)

    readonly property int line: Math.round(Fonts.body * 1.25)     // of the title
    Label {
        id: head
        height: root.line
        visible: root.title
        anchors { left: parent.left; right: mark.visible ? mark.left : parent.right; top: parent.top; margins: root.pad }
        text: root.title
        textFormat: Text.PlainText
        elide: Text.ElideRight
        horizontalAlignment: root.centred && !root.glyph ? Text.AlignHCenter : Text.AlignLeft
        color: root.quiet
        strong: true
    }
    Icon { id: mark; visible: root.glyph; name: root.glyph; color: root.quiet; anchors { right: parent.right; rightMargin: root.pad; verticalCenter: head.verticalCenter } }
    Item { id: body; anchors { fill: parent; margins: root.pad; topMargin: root.title ? root.pad + root.line + Metrics.s : root.pad } }
}
