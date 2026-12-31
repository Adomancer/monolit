import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    readonly property int percent: Power.hasBattery ? Power.percent : 84
    visible: sample || Power.hasBattery
    component Face: Item {
        id: face
        property color ink
        width: root.width
        height: root.height
        GiantText { anchors { fill: parent; margins: Metrics.l } text: root.percent; color: face.ink; alignY: .5 }
        Icon { anchors { right: parent.right; top: parent.top; margins: Metrics.m } name: Power.icon; color: face.ink }
    }
    ClippingRectangle {
        anchors.fill: parent
        visible: root.style === "block"
        radius: Metrics.radius
        color: Colors.ink
        Face { ink: Colors.paper }
        Rectangle { width: Math.round(root.width * root.percent / 100); height: root.height; clip: true; color: Power.low ? Colors.danger : Colors.paper; Face { ink: Colors.ink } }
    }
    GiantText { visible: root.style === "giant"; anchors.fill: parent; text: root.percent; color: Power.low ? Colors.danger : root.text; alignX: root.alignX; alignY: root.alignY }
}
