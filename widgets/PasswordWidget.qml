import QtQuick
import qs.components
import qs.services
import qs.theme

// Drawn here, filled in by the lock screen through `session`.
Widget {
    id: root
    property var session: null
    readonly property int typed: session ? session.typed : 5
    readonly property int most: Math.max(0, Math.floor((body.width - go.width - Metrics.l * 2) / (Metrics.snug + Metrics.s)))
    pad: 0
    color: session?.failed ? Colors.danger : Colors.paper
    Row {
        anchors { left: parent.left; leftMargin: Metrics.l; verticalCenter: parent.verticalCenter }
        spacing: Metrics.s
        Repeater { model: Math.min(root.typed, root.most); Rectangle { width: Metrics.snug; height: width; radius: width / 2; color: Colors.ink } }
    }
    Label { anchors { left: parent.left; leftMargin: Metrics.l; right: go.left; rightMargin: Metrics.s; verticalCenter: parent.verticalCenter } visible: root.typed === 0; text: root.session?.message ?? ""; elide: Text.ElideRight; color: Colors.ink }
    Rectangle {
        id: go
        anchors { right: parent.right; rightMargin: Metrics.s; verticalCenter: parent.verticalCenter }
        width: height
        height: parent.height - Metrics.s * 2
        radius: root.inner(Metrics.s)
        color: Colors.ink
        Icon { anchors.centerIn: parent; name: root.session?.busy ? "lock" : "arrowRight" }
    }
}
