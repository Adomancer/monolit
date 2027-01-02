import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme
import "../../logic/wall.mjs" as Logic

// The whole screen is a wall of pictures, near ones in similar colours. The desktop steps back into its own brick, and
// at the end the chosen brick grows into the desktop.
PanelWindow {
    id: root
    signal started
    signal done
    screen: Quickshell.screens.find(s => s.name === Panels.monitor) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monolit-wall"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    readonly property bool shown: Panels.active === "wallpaper"
    readonly property var order: Tones.order
    property string chosen                      // by path, because new pictures change the order
    readonly property int index: Math.max(0, order.indexOf(chosen))
    readonly property var wall: Logic.build(order, width, height, Metrics.gap)
    readonly property var laid: Logic.lay(wall, index)
    property bool touched: false
    property bool kept: false

    // 0 is the whole desktop, 1 is the wall. Without a choice, or with a wallpaper from elsewhere, it only fades.
    property bool begun: false
    property bool zoom: false
    property real back: begun && shown ? 1 : 0
    Behavior on back { Move { duration: root.zoom ? Motion.stretch : Motion.page } }
    onBackChanged: if (begun && !shown && back === 0) done()
    onShownChanged: {
        if (shown) { kept = false; return; }
        settle.stop();
        if (!kept) { zoom = false; Wallpapers.preview = ""; }
        if (!begun || back === 0) done();
    }
    // Starts when the picture of the desktop is there; it waits for a moment at most.
    Timer {
        property int turns: 0
        interval: 20; repeat: true; running: !root.begun
        onTriggered: if (++turns > 10 || turns > 1 && (bricks.itemAt(root.index)?.sharp ?? true)) root.begun = true
    }
    Component.onCompleted: { started(); chosen = Wallpapers.saved; zoom = order.includes(chosen); Tones.look(); keys.forceActiveFocus(); }
    Component.onDestruction: if (!kept) Wallpapers.preview = ""

    function choose(i: int): void {
        const path = order[Math.max(0, Math.min(order.length - 1, i))] ?? "";
        if (!path || path === chosen || !shown) return;
        touched = true;
        chosen = path;
        settle.restart();
    }
    function keep(): void {
        if (!order.length || !shown) return;
        kept = true;
        zoom = true;
        Wallpapers.save(order[index]);
        Panels.close();
    }
    // Passing over many pictures should not load each of them for the desktop, whose colours follow the chosen one.
    Timer { id: settle; interval: Motion.settle; onTriggered: Wallpapers.preview = root.chosen }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        opacity: root.zoom ? Math.max(.002, Math.min(1, root.back * 5)) : root.back
        Accessible.role: Accessible.List
        Accessible.name: I18n.t("key.wallpaper")
        Keys.onPressed: event => {
            const go = ({ [Qt.Key_Left]: [-1, 0], [Qt.Key_Right]: [1, 0], [Qt.Key_Up]: [0, -1], [Qt.Key_Down]: [0, 1] })[event.key];
            event.accepted = true;
            if (go) root.choose(Logic.step(root.wall, root.index, go[0], go[1]));
            else if (event.key === Qt.Key_Escape) Panels.close();
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) root.keep();
            else if (event.key === Qt.Key_Home) root.choose(0);
            else if (event.key === Qt.Key_End) root.choose(root.order.length - 1);
            else if (event.key === Qt.Key_PageUp) root.choose(Logic.leap(root.wall, root.index, -root.width));
            else if (event.key === Qt.Key_PageDown) root.choose(Logic.leap(root.wall, root.index, root.width));
            else event.accepted = false;
        }
        Rectangle { anchors.fill: parent; color: Colors.ink }
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            property real rest: 0
            onWheel: event => {
                rest -= (event.angleDelta.y || event.angleDelta.x) / 120;
                const whole = Math.trunc(rest);
                if (!whole) return;
                rest -= whole;
                let to = root.index;
                for (let i = 0; i < Math.abs(whole); i++) to = Logic.step(root.wall, to, Math.sign(whole), 0);
                root.choose(to);
            }
        }
        // Seen from so near at first that the chosen brick is the whole screen.
        Item {
            id: bed
            readonly property var big: root.laid.big ?? { x: 0, y: 0, w: root.width, h: root.height }
            readonly property real near: root.zoom ? 1 + (root.width / big.w - 1) * (1 - root.back) : 1
            readonly property real far: root.zoom ? root.back : 1
            width: root.width
            height: root.height
            transformOrigin: Item.TopLeft
            scale: near
            x: big.x * (far - near)
            y: big.y * (far - near)
            Repeater {
                id: bricks
                model: root.order.length
                Brick { view: root }
            }
        }
        Display { anchors.centerIn: parent; visible: !root.order.length; text: I18n.t("wallpaper.none", Wallpapers.folder); textFormat: Text.PlainText; font.pixelSize: Fonts.heading }
    }
    Watched { name: "wallpaper" }
}
