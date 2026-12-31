import QtQuick
import qs.components
import qs.theme

// A colour to pick. The chosen one carries a tick.
Press {
    id: root
    property color fill
    property bool on: false
    property string icon: on ? "check" : ""
    width: Metrics.xl
    height: Metrics.xl
    radius: Metrics.pill(height)
    base: fill
    border { width: Metrics.hair; color: on ? Colors.paper : Colors.lift(Colors.lift(fill)) }
    Icon { anchors.centerIn: parent; name: root.icon; font.pixelSize: Fonts.title; color: root.fill.hslLightness > .4 ? Colors.ink : Colors.paper }
}
