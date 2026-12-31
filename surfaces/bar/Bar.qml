import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme
import "../../logic/barlayout.mjs" as Layout

// The top or bottom edge. Carved, it is one mass with concave ends; otherwise a few shapes with the desktop between them.
PanelWindow {
    id: root
    required property ShellScreen modelData
    screen: modelData
    readonly property bool wanted: Config.values["bar.visible"]
    readonly property bool hides: Config.values["bar.autohide"]
    readonly property bool shown: wanted && (!hides || held || Panels.active !== "" && Panels.monitor === modelData.name)
    readonly property bool low: Config.values["bar.position"] === "bottom"
    readonly property bool focusedHere: Hyprland.focusedMonitor === Workspaces.monitor(modelData)
    readonly property int depth: Metrics.barZone + (Metrics.fused ? Metrics.radiusSlab : 0)
    readonly property var parts: Layout.parse(Config.values["bar.layout"])
    property bool held: false            // the pointer is on it, or has just left

    anchors { top: !root.low; bottom: root.low; left: true; right: true }
    implicitHeight: depth
    exclusiveZone: wanted && !hides ? Metrics.barZone : 0
    visible: wanted || Math.abs(slab.y - slab.rest) < depth
    color: "transparent"
    mask: Region {
        Region { item: Metrics.fused ? slab : left }
        Region { item: Metrics.fused || !centre.visible ? null : centre }
        Region { item: Metrics.fused ? null : right }
        Region { item: root.hides ? edge : null }
    }
    WlrLayershell.namespace: "monolit-bar"

    // What the pointer has to touch to bring a hidden bar back, and to keep it.
    Item {
        id: edge
        width: parent.width
        height: root.shown ? Metrics.barZone : Metrics.xs
        y: root.low ? parent.height - height : 0
    }
    HoverHandler { id: over; onHoveredChanged: if (hovered) { root.held = true; leave.stop(); } else leave.restart() }
    Timer { id: leave; interval: Motion.hold; onTriggered: root.held = over.hovered }

    Item {
        id: slab
        readonly property int rest: root.low ? parent.height - height : 0
        readonly property int inside: root.low ? 0 : Metrics.margin
        width: parent.width
        height: Metrics.barZone
        y: rest + (root.shown ? 0 : root.low ? root.depth : -root.depth)
        Behavior on y { Move { duration: root.shown ? Motion.enter : Motion.exit; leaving: !root.shown } }

        Loader { anchors.fill: parent; active: Metrics.fused; sourceComponent: Slab { wide: true; atBottom: root.low } }
        component Section: BarSection { y: slab.inside; screen: root.modelData; focusedHere: root.focusedHere }
        Section {
            id: left
            x: Math.max(Metrics.margin, Metrics.barPad)
            parts: root.parts.left
            room: Metrics.panel
        }
        // Carved, the middle follows the left. Otherwise it is in the middle of the screen, whatever the sides need.
        Section {
            id: centre
            parts: root.parts.centre
            room: Metrics.fused ? right.x - x - Metrics.l : parent.width - (Math.max(left.width, right.width) + Metrics.margin * 2) * 2
            x: Metrics.fused ? left.x + (left.visible ? left.width + Metrics.s : 0) : Math.round((parent.width - width) / 2)
        }
        Section {
            id: right
            ends: true
            anchors { right: parent.right; rightMargin: Math.max(Metrics.margin, Metrics.barPad) }
            parts: ["recording", ...root.parts.right]
            room: Metrics.panel
        }
    }
    IdleInhibitor { window: root; enabled: Awake.on }
    Component.onCompleted: Panels.bars = [...Panels.bars, root]
    Component.onDestruction: Panels.bars = Panels.bars.filter(b => b !== root)
    Watched { name: "bar" }
}
