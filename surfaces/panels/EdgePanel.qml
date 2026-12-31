import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

// A panel on one screen edge. Carved, it pours out of the bar; as a slab or as stones it slides in from the side.
// Its content exists only while it is visible.
PanelWindow {
    id: root
    required property string edge        // "left", "right" or "bottom"
    required property var pages          // panel name: Component
    property int thickness: Metrics.panel
    readonly property bool shown: Panels.active in pages
    readonly property bool flat: edge === "bottom"
    readonly property bool bare: Metrics.loose && !flat           // blocks straight on the desktop
    readonly property bool pours: Metrics.fused && !flat
    readonly property int spill: Metrics.fused ? Metrics.radiusSlab : Metrics.margin
    property string page
    readonly property bool low: Config.values["bar.position"] === "bottom"      // the bar, and what pours out of it

    screen: Quickshell.screens.find(s => s.name === Panels.monitor) ?? Quickshell.screens[0]
    anchors { top: !root.flat; bottom: true; left: root.edge !== "right"; right: root.edge !== "left" }
    implicitWidth: thickness + Metrics.margin + spill
    implicitHeight: thickness + Metrics.margin + spill
    exclusiveZone: 0
    margins { top: root.low || root.flat ? 0 : Panels.step; bottom: root.low ? Panels.step : 0 }
    visible: shown || slab.away < 1
    color: "transparent"
    mask: bare ? null : body
    Region { id: body; item: slab }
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
        // 0 is fully open, 1 is outside the screen or back in the bar.
        property real away: root.shown ? 0 : 1
        readonly property int pad: root.bare ? 0 : root.flat && Metrics.loose ? Metrics.s : Metrics.pad
        readonly property int above: root.pours ? Metrics.xs : pad
        readonly property int room: root.height - (root.bare ? 0 : root.pours ? 0 : Metrics.margin * 2)
        readonly property int wanted: (content.item?.implicitHeight ?? 0) + above + pad
        focus: true
        width: root.flat ? root.width - Metrics.margin * 2 : root.thickness
        // As tall as its content, unless only a sliver would be left.
        height: root.flat ? root.thickness : root.bare || wanted + Metrics.radiusSlab > room ? room : wanted
        x: (root.edge === "right" ? root.width - width - Metrics.margin : Metrics.margin) + (root.flat || root.pours ? 0 : Math.round(away * root.width) * (root.edge === "left" ? -1 : 1))
        y: root.flat ? root.height - height - Metrics.margin + Math.round(away * root.height) : root.pours ? (root.low ? root.height - height + Math.round(away * height) : -Math.round(away * height)) : root.bare ? 0 : root.low ? root.height - height - Metrics.margin : Metrics.margin
        Behavior on height { enabled: slab.away === 0 && !root.bare; Move {} }
        Behavior on away { Move { duration: root.shown ? Motion.enter : Motion.exit; leaving: !root.shown } }

        function step(forward: bool): void {
            const from = root.activeFocusItem ?? slab;
            from.nextItemInFocusChain(forward)?.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
        }
        Keys.onEscapePressed: Panels.close()
        Keys.onDownPressed: step(true)
        Keys.onUpPressed: step(false)

        // A click between loose stones belongs to the desktop, so it closes the panel.
        function onStone(at: point): bool {
            const field = content.item?.stones ?? content.item, spot = field ? mapToItem(field, at) : at;
            return !!field?.childAt(spot.x, spot.y);
        }
        TapHandler {
            enabled: root.bare
            property bool outside: false
            onPressedChanged: if (pressed) outside = !slab.onStone(point.pressPosition)
            onTapped: if (outside) Panels.close()
        }
        Backing { atLeft: root.edge === "left"; atBottom: root.flat || root.low; wide: root.flat; shown: slab.height * (1 - slab.away) }
        // Rounded, so content that scrolls or slides is never cut square.
        ClippingRectangle {
            anchors { fill: parent; margins: slab.pad; topMargin: root.low ? slab.pad : slab.above; bottomMargin: root.low ? slab.above : slab.pad }
            radius: root.bare ? 0 : Metrics.inside(Metrics.radiusSlab, slab.pad)
            color: "transparent"
            Loader {
                id: content
                width: parent.width
                // Loose stones stay next to the bar.
                readonly property bool sinks: root.bare && root.low
                height: sinks ? Math.min(parent.height, item?.implicitHeight ?? 0) : parent.height
                y: parent.height - height
                sourceComponent: root.pages[root.page] ?? null
                Move { id: turn; target: content; property: "x"; from: root.edge === "left" ? -slab.width : slab.width; to: 0 }
            }
        }
    }
    readonly property Item activeFocusItem: slab.Window.activeFocusItem
    Watched { name: "panel" }
}
