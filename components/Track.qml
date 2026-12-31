import QtQuick
import qs.theme

// A thick level. Text never lies on it. A round one still shows its thumb when it is empty.
Rectangle {
    id: root
    property real fill: 0
    property color fillColor: Colors.paper
    readonly property int least: Metrics.loose ? height : 0
    implicitHeight: Metrics.track
    radius: Metrics.loose ? height / 2 : Metrics.radiusInner
    color: Colors.sunk
    Rectangle {
        width: Math.round(root.least + (root.width - root.least) * Math.max(0, Math.min(1, root.fill)))
        height: root.height
        radius: Math.min(root.radius, width / 2)
        color: root.fillColor
    }
}
