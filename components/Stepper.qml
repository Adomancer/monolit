import QtQuick
import qs.theme

// One of several answers, reached with a button on each side. Left and Right do the same.
Rectangle {
    id: root
    property var options: []            // the words to show
    property int index: 0
    property string name
    signal picked(index: int)
    implicitWidth: Metrics.module * 8
    implicitHeight: Metrics.module
    radius: Metrics.radiusControl
    color: Colors.ink
    Accessible.role: Accessible.SpinBox
    Accessible.name: `${name} ${options[index] ?? ""}`
    function go(by: int): void { const to = index + by; if (to >= 0 && to < options.length) picked(to); }
    Keys.onLeftPressed: go(-1)
    Keys.onRightPressed: go(1)
    component Side: Press {
        property string icon
        width: height
        height: root.height - Metrics.xs * 2
        y: Metrics.xs
        radius: Metrics.inside(root.radius, Metrics.xs)
        base: "transparent"
        opacity: enabled ? 1 : .3
        Icon { anchors.centerIn: parent; name: parent.icon; font.pixelSize: Fonts.title }
    }
    Side { x: Metrics.xs; name: `${root.name} -`; icon: "caretLeft"; enabled: root.index > 0; onClicked: root.go(-1) }
    Label { anchors.centerIn: parent; width: Math.min(implicitWidth, root.width - root.height * 2); text: root.options[root.index] ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; strong: true }
    Side { anchors { right: parent.right; rightMargin: Metrics.xs } name: `${root.name} +`; icon: "caretRight"; enabled: root.index < root.options.length - 1; onClicked: root.go(1) }
}
