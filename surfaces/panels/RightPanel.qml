import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// One slab on the right edge for every "state" panel. Content exists only while it is visible.
PanelWindow {
    id: root
    readonly property bool shown: Panels.onRight
    property string page
    readonly property var pages: ({ system: "SystemPanel", network: "NetworkPanel", audio: "AudioPanel", today: "TodayPanel", music: "MusicPanel", power: "PowerPanel", tray: "TrayMenu" })

    screen: Quickshell.screens.find(s => s.name === Panels.monitor) ?? Quickshell.screens[0]
    anchors { top: true; right: true; bottom: true }
    implicitWidth: Metrics.panel
    exclusiveZone: 0
    visible: shown || slab.x < Metrics.panel
    color: "transparent"
    WlrLayershell.namespace: "monolit-panel"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Connections {
        target: Panels
        function onActiveChanged(): void {
            if (!Panels.onRight) return;
            const switching = root.page !== "" && root.page !== Panels.active;
            root.page = Panels.active;
            if (switching) turn.restart();
            slab.forceActiveFocus();
        }
    }
    onVisibleChanged: if (!visible) page = ""

    HyprlandFocusGrab {
        active: root.shown
        windows: [root, ...Panels.bars]
        onCleared: if (root.shown) Panels.close()
    }

    FocusScope {
        id: slab
        width: Metrics.panel
        height: parent.height
        focus: true
        x: root.shown ? 0 : Metrics.panel
        Behavior on x { Move { duration: root.shown ? Motion.enter : Motion.exit; leaving: !root.shown } }

        function step(forward: bool): void {
            const from = root.activeFocusItem ?? slab;
            from.nextItemInFocusChain(forward)?.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
        }
        Keys.onEscapePressed: Panels.close()
        Keys.onDownPressed: step(true)
        Keys.onUpPressed: step(false)

        Rectangle { anchors.fill: parent; color: Colors.ink }
        Loader {
            id: content
            width: parent.width
            height: parent.height
            source: root.page ? `${root.pages[root.page]}.qml` : ""
            Move { id: turn; target: content; property: "x"; from: Metrics.panel; to: 0 }
        }
    }
    readonly property Item activeFocusItem: slab.Window.activeFocusItem
}
