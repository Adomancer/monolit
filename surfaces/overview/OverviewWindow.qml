import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme
import "../../logic/overview.mjs" as Logic

// Workspaces as pillars: a base with the number, and a stone on it for every window. The open pillar is the desktop in
// small, with its windows alive. It starts as the whole screen and steps back, and grows into the chosen one at the end.
PanelWindow {
    id: root
    signal started
    signal done
    screen: Quickshell.screens.find(s => s.name === Panels.monitor) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monolit-overview"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    readonly property bool shown: Panels.active === "overview"
    property bool begun: false
    // Steps back once the windows have their pictures. Until then nothing of this is seen; it waits for a moment at most.
    Timer {
        property int turns: 0
        interval: 20; repeat: true; running: !root.begun
        onTriggered: {
            const all = Array.from({ length: stones.count }, (_, i) => stones.itemAt(i));
            if (++turns > 10 || turns > 1 && all.every(s => !s || s.ready)) root.begun = true;
        }
    }
    property real back: begun && shown ? 1 : 0      // 0 is the whole screen, 1 is where the pillars stand
    Behavior on back { Move { duration: root.shown ? Motion.stretch : Motion.enter } }
    onBackChanged: if (begun && !shown && back === 0) done()
    onShownChanged: {
        if (!begun) { done(); return; }
        if (shown) { entered = false; return; }
        // Closed without a choice: back to where we were.
        if (!entered) open = Workspaces.activeId(screen);
        if (back === 0) done();
    }
    property bool entered: false
    Component.onCompleted: { started(); Hyprland.refreshToplevels(); open = Workspaces.activeId(screen); keys.forceActiveFocus(); }

    readonly property var here: Workspaces.monitor(screen)
    readonly property var ids: Logic.ids(Workspaces.cells(screen))
    property int open: 1                    // the workspace whose pillar is open
    property string picked                  // the window chosen in it; empty is the last used one
    readonly property int openIndex: Math.max(0, ids.indexOf(open))
    onIdsChanged: if (ids.length && !ids.includes(open)) open = ids[ids.length - 1]

    readonly property var windows: Hyprland.toplevels.values.filter(t => t.wayland && t.workspace && ids.includes(t.workspace.id) && t.lastIpcObject?.at)
    function info(t: var): var { const o = t.lastIpcObject; return { id: t.address, x: o.at[0], y: o.at[1], w: o.size[0], h: o.size[1], floating: o.floating ? 1 : 0, used: o.focusHistoryID ?? 99, t }; }
    readonly property var piles: { const all = {}; for (const id of ids) all[id] = Logic.order(windows.filter(t => t.workspace.id === id).map(info)); return all; }
    readonly property var inside: piles[open] ?? []
    readonly property var current: inside.find(w => w.id === picked) ?? [...inside].sort((a, b) => a.used - b.used)[0] ?? null

    readonly property var plan: Logic.plan(ids.length, { width, height, margin: Math.max(Metrics.margin, Metrics.snug), gap: Metrics.gap, base: Metrics.block, column: Metrics.module * 3 })
    readonly property var whole: ({ x: 0, y: 0, w: width, h: height })

    function show(i: int): void { if (i < 0 || i >= ids.length) return; open = ids[i]; picked = ""; }
    function pick(step: int): void { if (!inside.length) return; const i = inside.indexOf(current); picked = inside[(i + step + inside.length) % inside.length].id; }
    // Grows into a workspace, and into one of its windows if it is given.
    function enter(id: int, address: string): void {
        entered = true;
        open = id;
        picked = "";
        if (address) picked = address;
        Panels.close();
        leave.restart();
    }
    // Hyprland gives the keyboard back to the last window when this one lets go of it, so the choice comes after that.
    Timer { id: leave; interval: 40; onTriggered: if (root.picked) Workspaces.focus(root.picked); else Workspaces.go(root.open) }
    function send(address: string, i: int): void { if (i >= 0 && i < ids.length) Workspaces.move(address, ids[i]); }
    Connections {
        target: Hyprland
        function onRawEvent(event: HyprlandEvent): void { if (/window|floating|fullscreen/.test(event.name)) again.restart(); }
    }
    Timer { id: again; interval: 60; onTriggered: Hyprland.refreshToplevels() }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        // The bar and the widgets are not in the small desktop, so they fade instead of vanishing.
        opacity: Math.max(.002, Math.min(1, root.back * 5))
        Keys.onPressed: event => {
            const shift = event.modifiers & Qt.ShiftModifier, at = root.openIndex, digit = event.key - Qt.Key_0;
            event.accepted = true;
            if (event.key === Qt.Key_Escape) Panels.close();
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) root.enter(root.open, root.current?.id ?? "");
            else if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
                const to = at + (event.key === Qt.Key_Left ? -1 : 1), id = root.current?.id;
                if (shift && id) root.send(id, to);
                root.show(to);
                if (shift && id) root.picked = id;
            }
            else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Down) root.pick(1);
            else if (event.key === Qt.Key_Backtab || event.key === Qt.Key_Up) root.pick(-1);
            else if (event.key === Qt.Key_Delete) { if (root.current) Workspaces.close(root.current.id); }
            else if (digit >= 0 && digit <= 9) root.enter(digit || 10, "");
            else event.accepted = false;
        }
        // The wallpaper from the cache, without the windows on it: only the pillars count now.
        Image { anchors.fill: parent; source: Paths.url(Wallpapers.shown); sourceSize: Qt.size(root.width * root.devicePixelRatio, root.height * root.devicePixelRatio); fillMode: Image.PreserveAspectCrop; asynchronous: true }
        Rectangle { anchors.fill: parent; color: Qt.alpha(Colors.ink, .6) }
        TapHandler { onTapped: Panels.close() }
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            property real rest: 0
            onWheel: event => {
                rest -= (event.angleDelta.y || event.angleDelta.x) / 120;
                const whole = Math.trunc(rest);
                if (whole) { rest -= whole; root.show(Math.max(0, Math.min(root.ids.length - 1, root.openIndex + whole))); }
            }
        }
        Repeater {
            id: pillars
            model: ScriptModel { values: root.ids }
            Pillar {
                required property int modelData
                required property int index
                number: modelData
                place: index
                view: root
            }
        }
        Repeater {
            id: stones
            model: ScriptModel { values: root.windows }
            WindowStone {
                required property var modelData
                window: modelData
                view: root
                pillar: pillars.count && pillars.itemAt(root.ids.indexOf(modelData.workspace?.id ?? 0))
            }
        }
    }
    property int aim: -1                    // the pillar under a stone that is being carried
    function aimAt(x: real): void { aim = Logic.under(ids.map((_, i) => { const p = pillars.itemAt(i); return { x: p.x, w: p.width }; }), x); }
    Watched { name: "overview" }
}
