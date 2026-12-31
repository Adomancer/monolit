import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// The top edge. Carved, it is one mass with concave ends; otherwise a few shapes with the desktop between them.
PanelWindow {
    id: root
    required property ShellScreen modelData
    screen: modelData
    readonly property bool shown: Config.values["bar.visible"]
    readonly property bool focusedHere: Hyprland.focusedMonitor === Workspaces.monitor(modelData)
    readonly property int depth: Metrics.barZone + (Metrics.fused ? Metrics.radiusSlab : 0)

    anchors { top: true; left: true; right: true }
    implicitHeight: depth
    exclusiveZone: shown ? Metrics.barZone : 0
    visible: shown || slab.y > -depth
    color: "transparent"
    mask: Region {
        Region { item: Metrics.fused ? slab : left }
        Region { item: Metrics.fused || !now.title ? null : centre }
        Region { item: Metrics.fused ? null : right }
    }
    WlrLayershell.namespace: "monolit-bar"

    Item {
        id: slab
        width: parent.width
        height: Metrics.barZone
        y: root.shown ? 0 : -root.depth
        Behavior on y { Move { duration: root.shown ? Motion.enter : Motion.exit; leaving: !root.shown } }

        Loader { anchors.fill: parent; active: Metrics.fused; sourceComponent: Slab { wide: true } }
        BarGroup {
            id: left
            x: Math.max(Metrics.margin, Metrics.barPad)
            y: Metrics.margin
            ground: Metrics.fused ? "transparent" : Colors.ink
            WorkspaceRow { screen: root.modelData }
        }
        // Carved, the title follows the numbers. Otherwise it is in the middle of the screen, whatever the sides need.
        BarGroup {
            id: centre
            readonly property int room: Metrics.fused ? right.x - x - Metrics.l : parent.width - (Math.max(left.width, right.width) + Metrics.margin * 2) * 2
            x: Metrics.fused ? left.x + left.width + Metrics.s : Math.round((parent.width - width) / 2)
            y: Metrics.margin
            visible: now.title !== ""
            ground: Metrics.fused ? "transparent" : Colors.ink
            NowBlock { id: now; focusedHere: root.focusedHere; largest: Math.min(centre.room, Metrics.panel + Metrics.block) - Metrics.barPad * 2 }
        }
        BarGroup {
            id: right
            anchors { right: parent.right; rightMargin: Math.max(Metrics.margin, Metrics.barPad) }
            y: Metrics.margin
            spacing: Metrics.pick(Metrics.gap, 0, Metrics.gap)
            ground: Metrics.pick("transparent", Colors.ink, "transparent")
            Recording {}
            Tray {}
            Status {}
            Clock {}
        }
    }
    IdleInhibitor { window: root; enabled: Awake.on }
    Component.onCompleted: Panels.bars = [...Panels.bars, root]
    Component.onDestruction: Panels.bars = Panels.bars.filter(b => b !== root)
}
