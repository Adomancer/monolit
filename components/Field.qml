import QtQuick
import qs.theme

// A paper stone to type in. Passwords show as squares.
Stone {
    id: root
    property alias text: input.text
    property string placeholder
    property bool secret: false
    property string icon
    property bool inside: false         // part of a stone, not one of its own
    readonly property int pad: inside ? Metrics.rowInset : Metrics.inset
    signal accepted(text: string)
    signal cancelled
    signal blurred                      // focus went elsewhere
    signal keyPressed(event: var)
    function focusInput(): void { input.forceActiveFocus(); }
    implicitWidth: inside ? Metrics.inner : Metrics.column
    implicitHeight: Metrics.row
    radius: Math.min(inside ? Metrics.radiusRow : Metrics.radius, height / 2)
    color: Colors.paper
    readonly property color ink: color.hslLightness > .4 ? Colors.ink : Colors.paper

    TextInput {
        id: input
        anchors { fill: parent; leftMargin: glyph.visible ? glyph.x + glyph.width + Metrics.m : root.pad; rightMargin: root.pad }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        activeFocusOnTab: true
        color: root.ink
        selectionColor: Colors.accent
        selectedTextColor: Colors.onAccent
        renderType: TextInput.NativeRendering
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        passwordCharacter: "■"
        font { family: Fonts.text; variableAxes: Fonts.medium; weight: Fonts.textWeight(false); pixelSize: Fonts.body }
        cursorDelegate: Rectangle { width: Metrics.hair; color: root.ink; visible: input.activeFocus }
        Accessible.name: root.placeholder
        Accessible.passwordEdit: root.secret
        onAccepted: root.accepted(text)
        onActiveFocusChanged: if (!activeFocus) root.blurred()
        Keys.onPressed: event => { if (event.key === Qt.Key_Escape) { event.accepted = true; root.cancelled(); } else root.keyPressed(event); }
    }
    Icon { id: glyph; visible: root.icon; name: root.icon; color: root.ink; anchors { left: parent.left; leftMargin: root.pad; verticalCenter: parent.verticalCenter } }
    Label { anchors { left: input.left; leftMargin: Metrics.xs; verticalCenter: parent.verticalCenter } visible: !input.text; text: root.placeholder; color: Colors.muted }
}
