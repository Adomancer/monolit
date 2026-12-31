import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.components
import qs.services
import qs.theme
import "../../logic/time.mjs" as Time
import "../../logic/text.mjs" as Body

// Used on screen and in the history. Click runs the default action; right click or Delete dismisses.
Press {
    id: root
    required property Notification note
    property bool popup: false
    readonly property bool critical: note?.urgency === NotificationUrgency.Critical
    readonly property var buttons: note?.actions.filter(a => a.identifier !== "default" && a.text) ?? []
    readonly property string picture: {
        if (note?.image) return note.image;
        return note?.appIcon ? Quickshell.iconPath(note.appIcon, true) : "";
    }
    name: note?.summary ?? ""
    base: popup ? Colors.ink : Colors.inkRaised
    implicitWidth: Metrics.panel
    implicitHeight: body.implicitHeight + Metrics.m * 2
    onClicked: if (note) Notifs.activate(note)
    Keys.onDeletePressed: note?.dismiss()

    TapHandler { acceptedButtons: Qt.RightButton | Qt.MiddleButton; onTapped: root.note?.dismiss() }
    Rectangle { visible: root.critical; width: Metrics.xs; height: parent.height; color: Colors.danger }
    Image {
        id: picture
        visible: root.picture && status === Image.Ready
        x: Metrics.l; y: Metrics.m
        width: visible ? Metrics.xxl : 0
        height: Metrics.xxl
        source: root.picture
        sourceSize: Qt.size(Metrics.xxl * 2, Metrics.xxl * 2)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Column {
        id: body
        anchors { left: picture.right; leftMargin: picture.visible ? Metrics.m : 0; right: parent.right; rightMargin: Metrics.l; top: parent.top; topMargin: Metrics.m }
        spacing: Metrics.xs
        Item {
            width: parent.width
            height: title.implicitHeight
            Label { id: title; anchors { left: parent.left; right: when.left; rightMargin: Metrics.m } text: root.note?.summary || (root.note?.appName ?? ""); textFormat: Text.PlainText; strong: true; elide: Text.ElideRight }
            Label {
                id: when
                anchors.right: parent.right
                // Read once per creation; the panel is short-lived.
                text: { const a = Time.ago(Date.now() - (root.note ? Notifs.receivedAt(root.note) : Date.now())); return root.popup ? (root.note?.appName ?? "") : I18n.t(a[0], a[1]); }
                textFormat: Text.PlainText
                color: Colors.muted
            }
        }
        Label {
            width: parent.width
            visible: text
            text: Body.plain(root.note?.body ?? "")
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: root.popup ? 3 : 4
            elide: Text.ElideRight
            color: root.critical ? Colors.paper : Colors.muted
        }
        Row {
            visible: root.buttons.length > 0
            topPadding: Metrics.s
            spacing: Metrics.gap
            Repeater {
                model: root.buttons.slice(0, 3)
                Press {
                    id: action
                    required property NotificationAction modelData
                    name: modelData.text
                    base: hovered ? Colors.accent : root.popup ? Colors.inkRaised : Colors.ink
                    width: Math.min(caption.implicitWidth + Metrics.m * 2, body.width / root.buttons.length)
                    height: Metrics.module
                    onClicked: modelData.invoke()
                    Label { id: caption; anchors.centerIn: parent; width: Math.min(implicitWidth, action.width - Metrics.s); text: action.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: action.hovered ? Colors.onAccent : Colors.paper }
                }
            }
        }
    }
}
