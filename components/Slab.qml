import QtQuick
import qs.theme

// The black mass. It grows from the bar, or from the bottom edge, along one side of the screen:
// its free corner is round and concave corners pour it into the edges it touches.
Item {
    id: root
    property bool atLeft: false
    property bool atBottom: false
    property bool wide: false            // spans the screen, so it has no free corner
    property real shown: height          // how much is out while it slides
    readonly property real side: wide ? 0 : Metrics.radiusSlab
    readonly property real beyond: atBottom ? -Metrics.radiusSlab : height
    default property alias content: body.data

    Rectangle {
        id: body
        anchors.fill: parent
        color: Colors.ground
        topLeftRadius: root.atBottom && !root.atLeft ? root.side : 0
        topRightRadius: root.atBottom && root.atLeft ? root.side : 0
        bottomLeftRadius: !root.atBottom && !root.atLeft ? root.side : 0
        bottomRightRadius: !root.atBottom && root.atLeft ? root.side : 0
    }
    Fillet { atLeft: root.atLeft; atTop: !root.atBottom; x: atLeft ? 0 : root.width - size; y: root.beyond }
    Fillet { visible: root.wide; atLeft: !root.atLeft; atTop: !root.atBottom; x: atLeft ? 0 : root.width - size; y: root.beyond }
    // Beside the slab, pinned to the edge it slides out of.
    Fillet {
        size: root.wide ? 0 : Math.max(0, Math.min(Metrics.radiusSlab, root.shown))
        atLeft: root.atLeft
        atTop: !root.atBottom
        x: atLeft ? root.width : -size
        y: root.atBottom ? root.shown - size : root.height - root.shown
    }
}
