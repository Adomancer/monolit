import QtQuick
import qs.theme

// A switch. With `detail` it is a wide stone that also says its state in words.
Press {
    id: root
    property bool on: false
    property string icon
    property string detail
    readonly property color ink: on ? Colors.accentInk : Colors.paper
    readonly property bool titled: detail || Metrics.fused
    readonly property int pad: detail ? Metrics.inset : Metrics.m
    base: on ? Colors.accent : Colors.block
    implicitWidth: Metrics.third
    implicitHeight: Metrics.tile
    Accessible.checkable: true
    Accessible.checked: on

    Icon { x: root.pad; y: Metrics.m; name: root.icon; color: root.ink; font.pixelSize: Fonts.large }
    Label { anchors { right: parent.right; top: parent.top; rightMargin: root.pad; topMargin: Metrics.m } text: root.detail; strong: true; color: root.ink }
    Label {
        visible: !root.titled
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: root.pad }
        text: root.name
        wrapMode: Text.Wrap
        maximumLineCount: 2
        elide: Text.ElideRight
        strong: true
        color: root.ink
        font.pixelSize: root.width < Metrics.third ? Fonts.small : Fonts.body
    }
    Display {
        visible: root.titled
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: root.pad; rightMargin: root.pad; bottomMargin: root.detail ? Metrics.s : Metrics.m }
        text: root.name
        fontSizeMode: Text.HorizontalFit
        verticalAlignment: Text.AlignBottom
        minimumPixelSize: Fonts.body
        elide: Text.ElideRight
        color: root.ink
        font.pixelSize: root.detail ? Fonts.heading : Fonts.title
    }
}
