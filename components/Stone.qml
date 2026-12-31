import QtQuick
import qs.theme

// A solid block. Short ones get full round ends by themselves when the radius allows it.
Rectangle {
    color: Colors.block
    radius: Math.min(Metrics.radius, height / 2)
    implicitWidth: Metrics.column
}
