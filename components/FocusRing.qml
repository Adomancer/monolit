import QtQuick
import qs.theme

// Keyboard focus. The pointer shows itself by lifting the colour instead.
Rectangle {
    objectName: "ring"
    anchors.fill: parent
    z: 1
    radius: parent.radius ?? 0
    color: "transparent"
    border { width: Metrics.ring; color: parent.color?.a > 0 && parent.color.hslLightness > .5 ? Colors.ink : Colors.paper }
}
