import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

// The desktop in small, drawn with the sizes and colours of now, so that a change shows before the window is closed.
ClippingRectangle {
    id: root
    property string style: Metrics.style
    property bool bare: false           // only the bar and a panel, for a small picture
    property bool panel: true
    property bool windows: false
    objectName: "stage"                 // the tests look at the real desktop instead
    readonly property bool fused: style === "carved"
    readonly property bool loose: style === "stones"
    readonly property real k: width / (bare ? 300 : 620)
    readonly property real size: bare ? k : k * Metrics.scale
    readonly property real tall: size * (fused ? 26 : 24) * (bare ? 1 : Metrics.barScale)
    readonly property real away: fused ? 0 : size * 7
    readonly property bool low: Config.values["bar.position"] === "bottom"
    readonly property bool barred: bare || Config.values["bar.visible"]
    readonly property real zone: barred ? away + tall : 0
    function round(v: real): real { return v * size * Metrics.roundness; }
    color: Colors.inkRaised
    radius: Metrics.radiusCard
    Image {
        anchors.fill: parent
        source: Paths.url(Wallpapers.shown)
        sourceSize: Qt.size(0, 480)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    component Shape: Rectangle { color: Colors.ground }
    // Two windows, with the gaps, corners and border that Hyprland gives them.
    Repeater {
        model: root.windows ? 2 : 0
        Rectangle {
            required property int index
            readonly property real out: Config.values["windows.gapsOut"] * root.k
            readonly property real between: Config.values["windows.gapsIn"] * root.k
            readonly property real half: (root.width - out * 2) / 2 - between
            x: out + index * (half + between * 2)
            y: out + (root.low ? 0 : root.zone)
            width: half
            height: root.height - root.zone - out * 2
            radius: Config.values["windows.rounding"] * root.k
            color: index ? Colors.lift(Colors.inkRaised) : Colors.inkRaised
            opacity: index ? Config.values["windows.inactive"] / 100 : 1
            border { width: Math.ceil(Config.values["windows.border"] * root.k); color: index ? Colors.muted : Colors.accent }
        }
    }
    Item {
        id: bar
        visible: root.barred
        x: root.away
        y: root.low ? root.height - height - root.away : root.away
        width: root.width - root.away * 2
        height: root.tall
        Shape { visible: !root.loose; anchors.fill: parent; radius: root.fused ? 0 : root.round(9) }
        Shape {
            width: marks.width + root.size * 16
            height: parent.height
            color: root.loose ? Colors.ground : "transparent"
            radius: Math.min(height / 2, root.round(12))
            Row {
                id: marks
                anchors.centerIn: parent
                spacing: root.size * 6
                Repeater {
                    model: root.bare ? 3 : 5
                    Rectangle {
                        required property int index
                        anchors.verticalCenter: parent.verticalCenter
                        width: root.size * (index === 1 ? 26 : 7)
                        height: root.size * (index === 1 ? 14 : 7)
                        radius: Metrics.pill(height)
                        color: index === 1 ? Colors.accent : Colors.muted
                    }
                }
            }
        }
        Shape {
            id: time
            anchors.right: parent.right
            width: root.size * 76
            height: parent.height
            color: root.loose ? Colors.paper : "transparent"
            radius: Math.min(height / 2, root.round(12))
            Display { visible: !root.bare; anchors.centerIn: parent; text: root.now; color: root.loose ? Colors.ink : Colors.paper; font.pixelSize: Math.max(1, root.size * 17) }
        }
    }
    property string now: I18n.time(new Date(), "HH:mm")
    // A panel. Stones stand on their own, the others lie on one slab.
    Item {
        id: open
        visible: root.panel
        readonly property real pad: root.loose ? 0 : root.size * 7
        readonly property real gap: root.size * (root.loose ? 6 : 5)
        width: root.size * (root.bare ? 96 : 178)
        height: big.height + gap + small.height + pad * 2
        x: root.width - width - root.away
        y: root.low ? root.height - root.zone - height - (root.fused ? 0 : gap) : root.zone + (root.fused ? 0 : gap)
        Shape {
            visible: !root.loose
            anchors.fill: parent
            radius: root.fused ? 0 : root.round(16)
            bottomLeftRadius: root.fused && !root.low ? root.round(18) : radius
            topLeftRadius: root.fused && root.low ? root.round(18) : radius
        }
        component Block: Rectangle { radius: Math.min(height / 2, root.round(root.loose ? 18 : 11)); color: root.loose ? Colors.ground : Colors.inkRaised }
        Block { id: big; x: open.pad; y: open.pad; width: open.width - open.pad * 2; height: root.size * (root.bare ? 30 : 62) }
        Row {
            id: small
            x: open.pad
            anchors { top: big.bottom; topMargin: open.gap }
            spacing: open.gap
            Block { width: (big.width - open.gap) / 2; height: root.size * (root.bare ? 26 : 50); color: Colors.accent }
            Block { width: (big.width - open.gap) / 2; height: root.size * (root.bare ? 26 : 50) }
        }
    }
}
