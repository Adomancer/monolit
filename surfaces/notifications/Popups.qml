import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// Incoming notifications, stacked at one of six places. Newest on top.
PanelWindow {
    id: root
    property string monitor
    readonly property int count: Notifs.popups.length
    onCountChanged: if (count === 1) monitor = Hyprland.focusedMonitor?.name ?? ""
    screen: Quickshell.screens.find(s => s.name === monitor) ?? Quickshell.screens[0]
    Spot { id: spot; name: Config.values["notifications.position"] }
    anchors { top: !spot.low; bottom: spot.low; left: spot.atLeft; right: spot.atRight }
    exclusiveZone: 0
    implicitWidth: Metrics.panel + spot.spill * (spot.centred ? 2 : 1) + (spot.centred ? 0 : Metrics.margin)
    implicitHeight: Math.max(1, slab.height + spot.spill + Metrics.margin)
    mask: Region { item: slab }
    // The panel already lists them, so they do not cover it.
    visible: count > 0 && !(spot.atRight && Panels.onRight || spot.atLeft && Panels.onLeft)
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monolit-notifications"

    // Carved, they lie on a slab that hangs from the bar. Otherwise each floats on its own.
    Item {
        id: slab
        readonly property int pad: Metrics.fused ? Metrics.pad : 0
        x: spot.x
        y: spot.y
        width: Metrics.panel
        height: list.y + list.height + pad
        Loader { anchors.fill: parent; active: Metrics.fused; sourceComponent: Backing { atLeft: spot.atLeft; atBottom: spot.low; centred: spot.centred } }
        Column {
            id: list
            x: slab.pad
            y: !Metrics.fused ? 0 : spot.low ? Metrics.pad : Metrics.xs
            spacing: Metrics.gap
            Repeater {
                model: ScriptModel { values: Notifs.popups }
                NotificationBlock {
                    id: block
                    required property Notification modelData
                    note: modelData
                    popup: true
                    transform: Translate { id: slide }
                    Move { target: slide; property: spot.centred ? "y" : "x"; from: spot.centred ? spot.fromY * root.height : spot.fromX * root.width; to: 0; duration: Motion.enter; running: true }
                    Timer {
                        running: root.visible && !block.hovered && !block.critical
                        interval: block.note?.expireTimeout > 0 ? block.note.expireTimeout : Config.values["notifications.timeout"]
                        onTriggered: Notifs.hide(block.note)
                    }
                }
            }
        }
    }
    Watched { name: "notifications" }
}
