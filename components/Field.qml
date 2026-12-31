import QtQuick
import qs.theme

// A white block to type in. Passwords show as squares.
Rectangle {
    id: root
    property alias text: input.text
    property string placeholder
    property bool secret: false
    property string icon
    signal accepted(text: string)
    signal cancelled
    signal blurred                      // focus went elsewhere
    signal keyPressed(event: var)
    function focusInput(): void { input.forceActiveFocus(); }
    implicitWidth: Metrics.panel
    implicitHeight: Metrics.row
    color: Colors.paper

    TextInput {
        id: input
        anchors { fill: parent; leftMargin: glyph.visible ? Metrics.xl + Metrics.m * 2 : Metrics.l; rightMargin: Metrics.l }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        activeFocusOnTab: true
        color: Colors.ink
        selectionColor: Colors.accent
        selectedTextColor: Colors.onAccent
        renderType: TextInput.NativeRendering
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        passwordCharacter: "■"
        font { family: Fonts.text; variableAxes: Fonts.medium; pixelSize: Fonts.body }
        cursorDelegate: Rectangle { width: Metrics.gap; color: Colors.ink; visible: input.activeFocus }
        Accessible.name: root.placeholder
        Accessible.passwordEdit: root.secret
        onAccepted: root.accepted(text)
        onActiveFocusChanged: if (!activeFocus) root.blurred()
        Keys.onPressed: event => { if (event.key === Qt.Key_Escape) { event.accepted = true; root.cancelled(); } else root.keyPressed(event); }
    }
    Icon { id: glyph; visible: root.icon; name: root.icon; color: Colors.ink; anchors { left: parent.left; leftMargin: Metrics.l; verticalCenter: parent.verticalCenter } }
    Label { anchors { left: input.left; verticalCenter: parent.verticalCenter } visible: !input.text; text: root.placeholder; color: Colors.muted }
}
