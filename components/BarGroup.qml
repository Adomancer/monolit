import QtQuick
import qs.theme

// Parts of the bar on one plate. Without a ground they lie directly on the bar.
Item {
    id: root
    property color ground: "transparent"
    property int plate: Metrics.bar
    readonly property int pad: ground.a > 0 && plate === Metrics.bar ? Metrics.barPad : 0
    property int least: 0
    property alias spacing: row.spacing
    default property alias content: row.data
    implicitWidth: Math.max(least, row.implicitWidth + pad * 2)
    implicitHeight: Metrics.bar
    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: root.plate; radius: root.plate === Metrics.bar ? Metrics.radiusBar : Metrics.radiusCell; color: root.ground }
    Row { id: row; anchors.horizontalCenter: parent.horizontalCenter; height: parent.height }
}
