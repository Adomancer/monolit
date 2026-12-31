import QtQuick
import qs.theme

// What lies behind a panel, by style: the carved mass, one floating slab, or nothing.
Loader {
    id: root
    property bool atLeft: false
    property bool atBottom: false
    property bool wide: false
    property bool centred: false         // touches no side, so it cannot pour into one
    property real shown: height          // how much of it is out while it slides
    anchors.fill: parent
    sourceComponent: Metrics.fused && !centred ? mass : Metrics.fused ? slab : Metrics.loose && !wide ? null : slab
    Component { id: mass; Slab { atLeft: root.atLeft; atBottom: root.atBottom; wide: root.wide; shown: root.shown } }
    Component { id: slab; Rectangle { radius: Metrics.radiusSlab; color: Colors.ground } }
}
