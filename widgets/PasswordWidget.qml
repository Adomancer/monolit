import QtQuick
import qs.components
import qs.services
import qs.theme

// Drawn here, filled in by the lock screen through `session`.
Widget {
    id: root
    property var session: null
    Stone {
        anchors.fill: parent
        color: root.session?.failed ? Colors.danger : Colors.paper
        Row {
            anchors { left: parent.left; leftMargin: Metrics.l; verticalCenter: parent.verticalCenter }
            spacing: Metrics.s
            Repeater { model: root.session ? Math.min(root.session.typed, Math.floor((root.width - Metrics.xxl * 2) / (Metrics.l + Metrics.s))) : 5; Rectangle { width: Metrics.l; height: Metrics.xl; radius: Math.min(Metrics.radiusSmall, width / 2); color: Colors.ink } }
        }
        Label { anchors { left: parent.left; leftMargin: Metrics.l; right: go.left; verticalCenter: parent.verticalCenter } visible: !!root.session && root.session.typed === 0; text: root.session?.message ?? ""; elide: Text.ElideRight; color: Colors.ink }
        Icon { id: go; anchors { right: parent.right; rightMargin: Metrics.l; verticalCenter: parent.verticalCenter } name: root.session?.busy ? "lock" : "arrowRight"; color: Colors.ink; font.pixelSize: Fonts.large }
    }
}
