import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme
import "../../logic/overview.mjs" as Logic

// A window: a stone with its icon in a closed pillar, the living window in the open one, and a stone again in the hand.
Item {
    id: root
    required property var view
    required property var window
    required property var pillar
    readonly property var pile: pillar?.pile ?? []
    readonly property int place: Math.max(0, pile.findIndex(w => w.id === window.address))
    readonly property var info: pile[place] ?? null
    readonly property real spread: pillar?.spread ?? 0
    readonly property var stone: {
        const s = Logic.stone(view.plan, Metrics.gap, pillar?.x ?? 0, pillar?.width ?? 0, place, Math.max(1, pile.length), Metrics.rowTall);
        // The closed pillars come up with their bases.
        s.y += (1 - view.back) * (view.height - view.plan.floor + s.h);
        return s;
    }
    property real held: drag.active ? 1 : 0
    Behavior on held { Move {} }
    property point grip
    readonly property var rect: {
        const laid = info && spread > 0 ? Logic.between(stone, Logic.spread(info, { x: view.here?.x ?? 0, y: view.here?.y ?? 0, w: view.width }, pillar.stage, Metrics.xs * view.back), spread) : stone;
        const w = view.plan.column, h = Metrics.rowTall;
        return held > 0 ? Logic.between(laid, { x: grip.x - w / 2, y: grip.y - h / 2, w, h }, held) : laid;
    }
    readonly property bool current: !!pillar?.opened && view.current?.id === window.address
    readonly property bool alive: spread > 0 && held < 1
    // The compositor ends a recording when the window changes its size, and only the missing picture tells. Then a new one is made.
    property bool lost: false
    Timer { interval: 300; repeat: true; running: !root.ready; onTriggered: { root.lost = true; root.lost = false; } }
    readonly property bool ready: !alive || (live.item?.hasContent ?? false)
    readonly property string picture: Quickshell.iconPath(Workspaces.entryOf(window)?.icon ?? "", true)
    visible: !!info
    z: held > 0 ? 1000 : info?.floating ? 100 + (99 - info.used) : 1
    x: rect.x
    y: rect.y
    width: rect.w
    height: rect.h
    Accessible.role: Accessible.Button
    Accessible.name: window.title

    ClippingRectangle {
        id: shape
        anchors.fill: parent
        readonly property real small: Math.min(Metrics.radius, root.height / 2)
        radius: Logic.mix(small, Metrics.inside(root.pillar?.corner ?? 0, Metrics.xs) * root.view.back, root.spread * (1 - root.held))
        color: hover.hovered ? Colors.lift(Colors.inkRaised) : root.spread > .5 ? Colors.inkRaised : Qt.alpha(Colors.ink, Colors.opacity)
        Loader {
            id: live
            anchors.fill: parent
            active: root.alive && !root.lost
            opacity: root.spread * (1 - root.held)
            sourceComponent: ScreencopyView { captureSource: root.window.wayland; live: true }
        }
        // The chosen one is the one in full light.
        Rectangle { anchors.fill: parent; color: Colors.ink; opacity: root.current || hover.hovered ? 0 : .45 * live.opacity * root.view.back; Behavior on opacity { enabled: root.view.back === 1; Move {} } }
        readonly property real size: Math.round(Math.min(Metrics.module, Math.min(root.width, root.height) * .6))
        IconImage { anchors.centerIn: parent; implicitSize: shape.size; source: root.picture; visible: root.picture; opacity: 1 - live.opacity * (live.item?.hasContent ? 1 : 0) }
        Icon { anchors.centerIn: parent; visible: !root.picture; name: "appWindow"; font.pixelSize: shape.size; opacity: 1 - live.opacity * (live.item?.hasContent ? 1 : 0) }
    }
    Rectangle { objectName: "ring"; anchors { fill: parent; margins: -width0 } readonly property int width0: Metrics.ring + 1; visible: root.current && root.held === 0; opacity: root.view.back * root.spread; radius: shape.radius + width0; color: "transparent"; border { width: Metrics.ring; color: Colors.accent } }

    HoverHandler { id: hover }
    TapHandler { onTapped: root.view.enter(root.window.workspace.id, root.window.address) }
    TapHandler { acceptedButtons: Qt.MiddleButton; onTapped: Workspaces.close(root.window.address) }
    DragHandler {
        id: drag
        target: null
        function follow(): void { root.grip = root.parent.mapFromItem(null, centroid.scenePosition.x, centroid.scenePosition.y); root.view.aimAt(root.grip.x); }
        onCentroidChanged: if (active) follow()
        onActiveChanged: {
            if (active) { follow(); return; }
            // The pillars may have moved under a hand that was still.
            root.view.aimAt(root.grip.x);
            const to = root.view.aim;
            root.view.aim = -1;
            if (to >= 0 && root.view.ids[to] !== root.window.workspace.id) root.view.send(root.window.address, to);
        }
    }
}
