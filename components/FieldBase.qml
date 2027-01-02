import QtQuick
import qs.theme

// A paper stone to type in: what Field and Password share. They bring the `input`.
Stone {
    id: root
    property Item input
    property string placeholder
    property string icon
    property bool inside: false         // part of a stone, not one of its own
    readonly property int pad: inside ? Metrics.rowInset : Metrics.inset
    readonly property int start: glyph.visible ? glyph.x + glyph.width + Metrics.m : pad
    signal accepted(text: string)
    signal cancelled
    signal blurred                      // focus went elsewhere
    signal keyPressed(event: var)
    function focusInput(): void { input.forceActiveFocus(); }
    implicitWidth: inside ? Metrics.inner : Metrics.column
    implicitHeight: Metrics.row
    radius: Math.min(inside ? Metrics.radiusRow : Metrics.radius, height / 2)
    color: Colors.paper
    readonly property color ink: color.a > 0 ? Colors.on(color) : Colors.paper

    component Caret: Rectangle { width: Metrics.hair; color: root.ink; visible: root.input?.activeFocus ?? false }
    Icon { id: glyph; visible: root.icon; name: root.icon; color: root.ink; anchors { left: parent.left; leftMargin: root.pad; verticalCenter: parent.verticalCenter } }
    Label { x: root.start + Metrics.xs; anchors.verticalCenter: parent.verticalCenter; visible: !root.input?.text; text: root.placeholder; color: root.ink === Colors.paper ? Colors.muted : Qt.alpha(root.ink, .65) }
}
