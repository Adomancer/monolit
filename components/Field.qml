import QtQuick
import qs.theme

// One line of text. A TextEdit, because a TextInput reads the whole clipboard each time it gets the focus: when the
// program that holds the clipboard does not answer, Qt waits two seconds and the shell stands still.
FieldBase {
    id: root
    property alias text: field.text
    property var tab: by => field.nextItemInFocusChain(by > 0)?.forceActiveFocus(Qt.TabFocusReason)     // a TextEdit would write it
    input: field
    Item {
        id: view
        anchors { fill: parent; leftMargin: root.start; rightMargin: root.pad }
        clip: true
        TextEdit {
            id: field
            // Follows the caret when the text is longer than the field.
            x: 0
            width: Math.max(view.width, contentWidth + Metrics.hair)
            anchors.verticalCenter: parent.verticalCenter
            textFormat: TextEdit.PlainText
            wrapMode: TextEdit.NoWrap
            selectByMouse: true
            activeFocusOnTab: true
            color: root.ink
            selectionColor: Colors.accent
            selectedTextColor: Colors.accentInk
            renderType: TextEdit.NativeRendering
            font { family: Fonts.text; variableAxes: Fonts.medium; weight: Fonts.textWeight(false); pixelSize: Fonts.body }
            cursorDelegate: FieldBase.Caret {}
            Accessible.name: root.placeholder
            function follow(): void { x = Math.min(0, Math.max(view.width - width, Math.max(-cursorRectangle.x, Math.min(x, view.width - Metrics.hair - cursorRectangle.x)))); }
            onCursorRectangleChanged: follow()
            onWidthChanged: follow()
            onTextChanged: if (/[\r\n\t]/.test(text)) { const at = cursorPosition; text = text.replace(/[\r\n\t]+/g, " "); cursorPosition = Math.min(at, length); }
            onActiveFocusChanged: if (!activeFocus) root.blurred()
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) { event.accepted = true; root.cancelled(); }
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { event.accepted = true; root.accepted(text); }
                else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) { event.accepted = true; root.tab(event.key === Qt.Key_Tab ? 1 : -1); }
                else root.keyPressed(event);
            }
        }
    }
}
