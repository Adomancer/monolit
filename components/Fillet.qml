import QtQuick
import QtQuick.Shapes
import qs.theme

// A concave corner: ink that fills the angle between two straight edges.
Shape {
    id: root
    property bool atLeft: false      // which side the ink is on
    property bool atTop: true
    property real size: Metrics.radiusSlab
    width: size
    height: size
    visible: size > 0
    preferredRendererType: Shape.CurveRenderer
    transform: Scale { origin { x: root.size / 2; y: root.size / 2 } xScale: root.atLeft ? 1 : -1; yScale: root.atTop ? 1 : -1 }
    ShapePath {
        strokeWidth: -1
        fillColor: Colors.ground
        PathLine { x: root.size; y: 0 }
        PathArc { x: 0; y: root.size; radiusX: root.size; radiusY: root.size; direction: PathArc.Counterclockwise }
        PathLine { x: 0; y: 0 }
    }
}
