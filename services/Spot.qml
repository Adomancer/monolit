import QtQuick
import qs.theme

// One of the six places a small window can have on a screen, by its name in the config.
QtObject {
    required property string name
    readonly property bool low: name.startsWith("bottom")
    readonly property bool atLeft: name.endsWith("Left")
    readonly property bool atRight: name.endsWith("Right")
    readonly property bool centred: !atLeft && !atRight
    // Carved shapes need room for the corners that pour them into the edge.
    readonly property int spill: Metrics.fused ? Metrics.radiusSlab : Metrics.margin
    readonly property int x: atLeft ? Metrics.margin : spill
    readonly property int y: low ? spill : Metrics.margin
    // Where it comes from: the nearest side, or the edge it hangs on.
    readonly property int fromX: centred ? 0 : atLeft ? -1 : 1
    readonly property int fromY: centred ? (low ? 1 : -1) : 0
}
