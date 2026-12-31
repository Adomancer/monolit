import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

PanelWindow {
    id: root
    required property ShellScreen modelData
    screen: modelData
    readonly property bool shown: Config.values["bar.visible"]
    readonly property bool focusedHere: Hyprland.focusedMonitor === Workspaces.monitor(modelData)

    anchors { top: true; left: true; right: true }
    implicitHeight: Metrics.module
    exclusiveZone: shown ? Metrics.module : 0
    visible: shown || slab.y > -Metrics.module
    color: "transparent"
    WlrLayershell.namespace: "monolit-bar"

    Rectangle {
        id: slab
        width: parent.width
        height: Metrics.module
        color: Colors.ink
        y: root.shown ? 0 : -Metrics.module
        Behavior on y { Move { duration: root.shown ? Motion.enter : Motion.exit; leaving: !root.shown } }

        WorkspaceRow { id: workspaces; screen: root.modelData }
        Label {
            anchors { left: workspaces.right; right: right.left; leftMargin: Metrics.m; rightMargin: Metrics.m; verticalCenter: parent.verticalCenter }
            visible: Config.values["bar.showTitle"] && root.focusedHere
            text: Workspaces.title
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Colors.muted
        }
        Row {
            id: right
            anchors.right: parent.right
            Recording {}
            Tray {}
            Status {}
            BarButton {
                base: Colors.paper
                name: clock.text
                onClicked: Panels.toggle("today")
                Item { width: Metrics.s / 2; height: 1 }
                Display { id: clock; anchors.verticalCenter: parent.verticalCenter; color: Colors.ink; font.pixelSize: Fonts.large; text: Qt.formatDateTime(time.date, Config.values["clock.format"]) }
                Item { width: Metrics.s / 2; height: 1 }
            }
        }
    }
    IdleInhibitor { window: root; enabled: Awake.on }
    Component.onCompleted: Panels.bars = [...Panels.bars, root]
    Component.onDestruction: Panels.bars = Panels.bars.filter(b => b !== root)
    SystemClock { id: time; precision: SystemClock.Minutes }
}
