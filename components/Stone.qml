import QtQuick
import qs.theme

// A solid block. Short ones get full round ends by themselves when the radius allows it.
Rectangle {
    color: Colors.block
    radius: Math.min(Metrics.radius, height / 2)
    // The corner as it is drawn, and the one that fits something `gap` inside it.
    readonly property real corner: Math.min(radius, width / 2, height / 2)
    function inner(gap: real): real { return Metrics.inside(corner, gap); }
    implicitWidth: Metrics.column
}
