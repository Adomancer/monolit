import QtQuick
import qs.theme

// A field whose text shows as squares, unless it is `plain`.
FieldBase {
    id: root
    property alias text: field.text
    property bool plain: false
    input: field
    TextInput {
        id: field
        anchors { fill: parent; leftMargin: root.start; rightMargin: root.pad }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        activeFocusOnTab: true
        color: root.ink
        selectionColor: Colors.accent
        selectedTextColor: Colors.accentInk
        renderType: TextInput.NativeRendering
        echoMode: root.plain ? TextInput.Normal : TextInput.Password
        passwordCharacter: "■"
        font { family: Fonts.text; variableAxes: Fonts.medium; weight: Fonts.textWeight(false); pixelSize: Fonts.body }
        cursorDelegate: FieldBase.Caret {}
        Accessible.name: root.placeholder
        Accessible.passwordEdit: !root.plain
        onAccepted: root.accepted(text)
        onActiveFocusChanged: if (!activeFocus) root.blurred()
        Keys.onPressed: event => { if (event.key === Qt.Key_Escape) { event.accepted = true; root.cancelled(); } else root.keyPressed(event); }
    }
}
