import QtQuick
import Quickshell.Widgets
import qs.theme

// A hollow that fills from the left. The giant number in it flips colour where the fill covers it.
Rectangle {
    id: root
    property string text
    property real fill: 0
    property color fillColor: Colors.paper
    readonly property real least: 0
    readonly property int reach: fill > 0 ? Math.max(radius * 2, Math.round(width * Math.min(1, fill))) : 0
    color: Colors.sunk
    radius: Metrics.inside(Metrics.radius, Metrics.s)

    component Number: GiantText { x: Metrics.m; y: Metrics.m; width: root.width - Metrics.m * 2; height: root.height - Metrics.m * 2; text: root.text; alignY: .5 }
    Number {}
    ClippingRectangle { width: root.reach; height: root.height; radius: root.radius; color: root.fillColor; Number { color: Colors.ink } }
}
