import QtQuick
import qs.theme

// On or off, as a knob in a track.
Press {
    id: root
    property bool on: false
    property color ground: Colors.ink
    implicitWidth: Metrics.module * 2 - Metrics.s
    implicitHeight: Metrics.module
    radius: Math.min(Metrics.radius, height / 2)
    base: on ? Colors.accent : ground
    Accessible.role: Accessible.CheckBox
    Accessible.checked: on
    Rectangle {
        readonly property int free: Metrics.xs + Metrics.hair
        x: root.on ? root.width - width - free : free
        y: free
        width: height
        height: root.height - free * 2
        radius: Math.max(0, root.radius - free)
        color: root.on ? Colors.onAccent : Colors.muted
        Behavior on x { Move {} }
    }
}
