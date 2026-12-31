import QtQuick
import qs.components
import qs.theme
import "../../logic/config.mjs" as Schema

// A small screen with the six places on it.
Stone {
    id: root
    property string value
    property var nameOf
    signal picked(place: string)
    color: Metrics.fused ? Colors.ink : Colors.inkRaised
    border { width: Metrics.hair; color: Colors.muted }
    radius: Math.min(Metrics.radiusInner, height / 4)
    Grid {
        anchors { fill: parent; margins: Metrics.s }
        columns: 3
        columnSpacing: Metrics.s
        rowSpacing: Metrics.m
        Repeater {
            model: Schema.PLACES
            Press {
                required property string modelData
                name: root.nameOf(modelData)
                width: (parent.width - Metrics.s * 2) / 3
                height: (parent.height - Metrics.m) / 2
                radius: Math.min(Metrics.radiusSmall, height / 2)
                base: root.value === modelData ? Colors.accent : Colors.lift(root.color)
                onClicked: root.picked(modelData)
            }
        }
    }
}
