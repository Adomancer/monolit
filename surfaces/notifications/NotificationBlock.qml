import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme
import "../../logic/time.mjs" as Time
import "../../logic/text.mjs" as Body

// Used on screen and in the history. Click runs the default action; right click or Delete dismisses.
Press {
    id: root
    required property var note         // a Notification, or one that was stored
    property bool popup: false
    readonly property bool critical: note?.urgency === NotificationUrgency.Critical
    // A screenshot can be drawn on, also after a restart, when its sender is long gone.
    readonly property string drawing: note?.edit ?? note?.hints?.["x-monolit-edit"] ?? ""
    readonly property var buttons: [...(drawing ? [{ text: I18n.t("capture.edit"), invoke: () => { const path = drawing; Notifs.dismiss(note); Panels.close(); Capture.edit(path); } }] : []), ...(note?.actions.filter(a => a.identifier !== "default" && a.text) ?? [])]
    readonly property string picture: {
        if (note?.image) return note.image.startsWith("/") ? Paths.url(note.image) : note.image;
        return note?.appIcon ? Quickshell.iconPath(note.appIcon, true) : "";
    }
    name: note?.summary ?? ""
    base: popup ? Colors.popup : Colors.block
    radius: popup && !Metrics.fused ? Metrics.radiusSlab : Metrics.radius
    implicitWidth: popup && !Metrics.fused ? Metrics.panel : Metrics.column
    implicitHeight: Math.max(body.implicitHeight + Metrics.m * 2, picture.visible ? Metrics.xxl + Metrics.snug * 2 : 0)
    onClicked: if (note) Notifs.activate(note)
    Keys.onDeletePressed: Notifs.dismiss(note)

    TapHandler { acceptedButtons: Qt.RightButton | Qt.MiddleButton; onTapped: Notifs.dismiss(root.note) }
    Rectangle { visible: root.critical; x: Metrics.s; anchors.verticalCenter: parent.verticalCenter; width: Metrics.xs; height: Math.max(Metrics.l, parent.height - Metrics.radius * 2); radius: width / 2; color: Colors.danger }
    ClippingRectangle {
        id: picture
        visible: root.picture && shot.status === Image.Ready
        x: visible ? Metrics.snug : Metrics.l
        y: Metrics.snug
        width: visible ? Metrics.xxl : 0
        height: Metrics.xxl
        radius: root.inner(Metrics.snug)
        color: "transparent"
        Image { id: shot; anchors.fill: parent; source: root.picture; sourceSize: Qt.size(Metrics.xxl * 2, Metrics.xxl * 2); fillMode: Image.PreserveAspectCrop; asynchronous: true }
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
                width: Math.min(implicitWidth, parent.width * .4)
                elide: Text.ElideRight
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
            spacing: Metrics.s
            Repeater {
                model: root.buttons.slice(0, 3)
                Press {
                    id: action
                    required property var modelData
                    name: modelData.text
                    radius: Math.min(Metrics.radiusButton, height / 2)
                    base: hovered ? Colors.accent : Qt.colorEqual(root.base, Colors.ground) ? Colors.inkRaised : Colors.ink
                    width: Math.min(caption.implicitWidth + Metrics.m * 2, (body.width - Metrics.s * 2) / root.buttons.length)
                    height: Metrics.module
                    onClicked: modelData.invoke()
                    Label { id: caption; anchors.centerIn: parent; width: Math.min(implicitWidth, action.width - Metrics.snug * 2); text: action.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: action.hovered ? Colors.accentInk : Colors.paper }
                }
            }
        }
    }
}
