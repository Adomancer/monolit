import QtQuick
import Quickshell.Io
import qs.components
import qs.services
import qs.theme
import "../../logic/keys.mjs" as Logic

// Every shortcut, read from Hyprland when the panel opens. It only shows them: nothing here can be pressed.
Item {
    id: root
    anchors.fill: parent
    property var all: []
    readonly property var shown: Logic.list(all, field.text, (key, other) => I18n.has(key) ? I18n.t(key) : other ?? key)
    function takeFocus(): void { field.focusInput(); }
    function scroll(by: real): void { list.contentY = Math.max(0, Math.min(list.contentHeight - list.height, list.contentY + by)); }
    onShownChanged: list.positionViewAtBeginning()
    Keys.onDownPressed: scroll(Metrics.row)
    Keys.onUpPressed: scroll(-Metrics.row)
    Keys.onPressed: event => {
        if (event.key !== Qt.Key_PageDown && event.key !== Qt.Key_PageUp) return;
        event.accepted = true;
        scroll(event.key === Qt.Key_PageDown ? list.height : -list.height);
    }
    Process {
        running: true
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector { onStreamFinished: { try { root.all = Logic.rows(JSON.parse(text)); } catch (e) { console.warn("shortcuts could not be read:", e); } } }
    }

    readonly property int above: Metrics.loose ? Metrics.gap : 0
    readonly property int inside: list.visible ? list.contentHeight : empty.height
    implicitHeight: above * 2 + field.height + Metrics.gap + inside + Metrics.groupPad * 2

    Field { id: field; y: root.above; height: Metrics.search; icon: "keyboard"; placeholder: I18n.t("keys.search"); onCancelled: Panels.close() }
    Stone {
        visible: Metrics.loose
        anchors { top: field.bottom; topMargin: Metrics.gap }
        height: (list.visible ? list.height : empty.height) + Metrics.groupPad * 2
    }
    Note { id: empty; x: Metrics.groupPad; anchors { top: field.bottom; topMargin: Metrics.gap + Metrics.groupPad } visible: root.shown.length === 0; text: I18n.t("keys.none") }
    ListView {
        id: list
        visible: count > 0
        x: Metrics.groupPad
        width: Metrics.inner
        anchors { top: field.bottom; topMargin: Metrics.gap + Metrics.groupPad }
        height: Math.min(contentHeight, root.height - y - root.above - Metrics.groupPad)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        // All rows at once: with two heights the list could only guess its length.
        cacheBuffer: 10000
        model: root.shown
        delegate: Item {
            id: row
            required property var modelData
            readonly property bool heading: !!modelData.heading
            width: Metrics.inner
            height: Metrics.row
            Label { visible: row.heading; anchors { left: parent.left; leftMargin: Metrics.rowInset; bottom: parent.bottom; bottomMargin: Metrics.s } text: row.modelData.heading ?? ""; strong: true; color: Colors.muted }
            Label {
                visible: !row.heading
                anchors { left: parent.left; leftMargin: Metrics.rowInset; right: caps.left; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter }
                text: row.modelData.name ?? ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
            }
            Row {
                id: caps
                anchors { right: parent.right; rightMargin: Metrics.s; verticalCenter: parent.verticalCenter }
                spacing: Metrics.xs
                Repeater {
                    model: row.modelData.caps ?? []
                    Rectangle {
                        id: key
                        required property string modelData
                        width: Math.max(height, letter.implicitWidth + Metrics.s * 2)
                        height: Metrics.xl
                        radius: Metrics.inside(Metrics.radiusRow, Metrics.s)
                        color: Colors.inkRaised
                        Label { id: letter; anchors.centerIn: parent; text: key.modelData; textFormat: Text.PlainText; font.pixelSize: Fonts.small; strong: true }
                    }
                }
            }
        }
    }
}
