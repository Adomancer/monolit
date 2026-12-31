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
    color: Colors.ink
    radius: Metrics.radiusControl
    Grid {
        anchors { fill: parent; margins: Metrics.s }
        columns: 3
        columnSpacing: Metrics.s
        rowSpacing: Metrics.s
        Repeater {
            model: Schema.PLACES
            Press {
                required property string modelData
                name: root.nameOf(modelData)
                width: (parent.width - Metrics.s * 2) / 3
                height: (parent.height - Metrics.s) / 2
                radius: root.inner(Metrics.s)
                base: root.value === modelData ? Colors.accent : Colors.lift(root.color)
                onClicked: root.picked(modelData)
            }
        }
    }
}
