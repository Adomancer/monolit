import QtQuick
import qs.theme

// A thick level. Text never lies on it. A round one still shows its thumb when it is empty.
Rectangle {
    id: root
    property real fill: 0
    property real around: Metrics.radius   // the corner of the block it lies in
    property color fillColor: Colors.paper
    readonly property int least: Metrics.loose ? height : 0
    implicitHeight: Metrics.track
    radius: Metrics.loose ? Metrics.pill(height) : Math.min(height / 2, Metrics.inside(around, Metrics.pick(Metrics.s, Metrics.pad, 0)))
    color: Colors.sunk
    Rectangle {
        width: Math.round(root.least + (root.width - root.least) * Math.max(0, Math.min(1, root.fill)))
        height: root.height
        radius: Math.min(root.radius, width / 2)
        color: root.fillColor
    }
}
