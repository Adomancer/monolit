import QtQuick
import QtQuick.Shapes
import qs.theme
import "../logic/logo.mjs" as Logo

// The logo. The stone in the doorway has the accent of the wallpaper. Set the height; the width follows.
Item {
    id: root
    property color color: Colors.paper
    property color stone: Colors.accent
    property bool named: false          // with the name beside it
    readonly property real unit: height / Logo.SIZE
    implicitWidth: unit * (named ? Logo.WIDTH : Logo.SIZE)
    Accessible.role: Accessible.Graphic
    Accessible.name: "Monolit"

    component Part: ShapePath {
        id: part
        property string path
        strokeWidth: -1
        fillRule: ShapePath.OddEvenFill
        PathSvg { path: part.path }
    }
    Shape {
        preferredRendererType: Shape.CurveRenderer
        transform: [Translate { x: -Logo.INSET; y: -Logo.INSET }, Scale { xScale: root.unit; yScale: root.unit }]
        Part { path: Logo.BLOCK; fillColor: root.color }
        Part { path: Logo.STONE; fillColor: root.stone }
        Part { path: root.named ? Logo.NAME : ""; fillColor: root.color }
    }
}
