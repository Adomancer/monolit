import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// Incoming notifications, stacked under the bar. Newest on top.
PanelWindow {
    id: root
    property string monitor
    readonly property int count: Notifs.popups.length
    onCountChanged: if (count === 1) monitor = Hyprland.focusedMonitor?.name ?? ""
    screen: Quickshell.screens.find(s => s.name === monitor) ?? Quickshell.screens[0]
    anchors { top: true; right: true }
    exclusiveZone: 0
    implicitWidth: Metrics.panel
    implicitHeight: Math.max(1, list.height)
    // The panel already lists them, so they do not cover it.
    visible: count > 0 && !Panels.onRight
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monolit-notifications"

    Column {
        id: list
        spacing: Metrics.gap
        Repeater {
            model: ScriptModel { values: Notifs.popups }
            NotificationBlock {
                id: block
                required property Notification modelData
                note: modelData
                popup: true
                transform: Translate { id: slide }
                Move { target: slide; property: "x"; from: Metrics.panel; to: 0; duration: Motion.enter; running: true }
                Timer {
                    running: root.visible && !block.hovered && !block.critical
                    interval: block.note?.expireTimeout > 0 ? block.note.expireTimeout : Config.values["notifications.timeout"]
                    onTriggered: Notifs.hide(block.note)
                }
            }
        }
    }
}
