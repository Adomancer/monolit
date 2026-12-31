import QtQuick
import Quickshell.Io
import qs.components
import qs.services
import qs.theme
import "../../logic/clips.mjs" as Clips

Item {
    id: root
    anchors.fill: parent
    property bool sure: false
    readonly property var shown: Clips.filter(Clipboard.clips, field.text)
    function takeFocus(): void { field.focusInput(); }
    Component.onCompleted: Clipboard.refresh()
    onShownChanged: list.currentIndex = Math.min(Math.max(0, list.currentIndex), shown.length - 1)

    function pick(clip: var): void { if (clip) { Panels.close(); Clipboard.copy(clip); } }
    Keys.onDownPressed: list.incrementCurrentIndex()
    Keys.onUpPressed: list.decrementCurrentIndex()
    // Delete on its own edits the search; Shift+Delete removes the entry.
    function handleKey(event: var): void {
        if (event.key !== Qt.Key_Delete || !(event.modifiers & Qt.ShiftModifier)) return;
        event.accepted = true;
        const clip = root.shown[list.currentIndex];
        if (clip) Clipboard.remove(clip);
    }

    Field { id: field; icon: "clipboard"; placeholder: I18n.t("clipboard.search"); onAccepted: root.pick(root.shown[list.currentIndex]); onCancelled: Panels.close(); onKeyPressed: event => root.handleKey(event) }
    Heading {
        id: heading
        anchors.top: field.bottom
        text: I18n.t("clipboard.title")
        action: Clipboard.clips.length ? I18n.t(root.sure ? "clipboard.sure" : "clipboard.wipe") : ""
        onClicked: if (root.sure) { root.sure = false; Clipboard.wipe(); } else root.sure = true
    }
    Note { anchors.top: heading.bottom; visible: root.shown.length === 0; text: I18n.t(Clipboard.clips.length ? "launcher.none" : "clipboard.none") }
    ListView {
        id: list
        anchors { top: heading.bottom; bottom: parent.bottom; left: parent.left; right: parent.right }
        spacing: Metrics.gap
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0
        model: root.shown
        delegate: Rectangle {
            id: row
            required property var modelData
            required property int index
            readonly property bool current: ListView.isCurrentItem
            width: Metrics.panel
            height: modelData.image ? Metrics.block : Math.max(Metrics.row, text.implicitHeight + Metrics.m * 2)
            color: current ? Colors.accent : Colors.inkRaised

            Label {
                id: text
                visible: !row.modelData.image
                anchors { left: parent.left; right: parent.right; leftMargin: Metrics.l; rightMargin: Metrics.l; verticalCenter: parent.verticalCenter }
                text: row.modelData.text
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
                color: row.current ? Colors.onAccent : Colors.paper
            }
            Image {
                id: picture
                anchors { fill: parent; margins: Metrics.xs }
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                cache: false
                sourceSize: Qt.size(Metrics.panel, Metrics.block)
            }
            Process {
                running: row.modelData.image
                command: ["sh", "-c", 'umask 077; mkdir -p "$1" && { [ -s "$1/$2" ] || cliphist decode "$2" > "$1/$2"; }', "sh", Clipboard.cache, row.modelData.id]
                onExited: code => { if (code === 0) picture.source = `file://${Clipboard.cache}/${row.modelData.id}`; }
            }
            TapHandler { onTapped: root.pick(row.modelData) }
            HoverHandler { id: hover }
            Rectangle { visible: hover.hovered && !row.current; width: Metrics.xs; height: parent.height; color: Colors.paper }
        }
    }
}
