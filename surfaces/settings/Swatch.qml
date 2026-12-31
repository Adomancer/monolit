import QtQuick
import qs.components
import qs.theme

// A colour to pick. The chosen one carries a tick.
Press {
    id: root
    property color fill
    property bool on: false
    property string icon: on ? "check" : ""
    width: Metrics.module
    height: Metrics.module
    radius: Math.min(Metrics.radiusInner, height / 2)
    base: fill
    border { width: Metrics.hair; color: on ? Colors.paper : Colors.lift(Colors.lift(fill)) }
    Icon { anchors.centerIn: parent; name: root.icon; color: root.fill.hslLightness > .4 ? Colors.ink : Colors.paper }
}
