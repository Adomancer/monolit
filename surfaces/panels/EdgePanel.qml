import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// A slab on one screen edge. Its content exists only while it is visible.
PanelWindow {
    id: root
    required property string edge        // "left", "right" or "bottom"
    required property var pages          // panel name: Component
    property int thickness: Metrics.panel
    readonly property bool shown: Panels.active in pages
    readonly property bool flat: edge === "bottom"
    property string page

    screen: Quickshell.screens.find(s => s.name === Panels.monitor) ?? Quickshell.screens[0]
    anchors { top: !root.flat; bottom: true; left: root.edge !== "right"; right: root.edge !== "left" }
    implicitWidth: thickness
    implicitHeight: thickness
    exclusiveZone: 0
    visible: shown || slab.away < 1
    color: "transparent"
    WlrLayershell.namespace: "monolit-panel"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Connections {
        target: Panels
        function onActiveChanged(): void {
            if (!root.shown) return;
            const switching = root.page !== "" && root.page !== Panels.active;
            root.page = Panels.active;
            if (switching) turn.restart();
            if (content.item?.takeFocus) content.item.takeFocus(); else slab.forceActiveFocus();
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
        // 0 is fully open, 1 is outside the screen.
        property real away: root.shown ? 0 : 1
        width: parent.width
        height: parent.height
        focus: true
        x: root.flat ? 0 : Math.round(away * width) * (root.edge === "left" ? -1 : 1)
        y: root.flat ? Math.round(away * height) : 0
        Behavior on away { Move { duration: root.shown ? Motion.enter : Motion.exit; leaving: !root.shown } }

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
            sourceComponent: root.pages[root.page] ?? null
            Move { id: turn; target: content; property: "x"; from: root.edge === "left" ? -Metrics.panel : Metrics.panel; to: 0 }
        }
    }
    readonly property Item activeFocusItem: slab.Window.activeFocusItem
}
