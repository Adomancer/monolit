import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme
import "../../logic/spectrum.mjs" as Logic

// Every picture at once: a spectrum of bars in the order of their colours. Those near the pointer open up and show
// their picture, and the open one is previewed on the real desktop.
Item {
    id: root
    anchors.fill: parent
    property bool kept: false
    property string chosen                      // by path, because new pictures change the order
    property bool touched: false
    readonly property var order: Tones.order
    readonly property int index: Math.max(0, order.indexOf(chosen))
    property real at: index
    property int near: index                    // pictures are loaded around here; it waits for a fast pointer
    Behavior on at { enabled: root.touched; Move {} }
    onIndexChanged: calm.restart()
    Timer { id: calm; interval: 50; onTriggered: root.near = root.index }

    readonly property int openWidth: Math.round(field.height * 16 / 9)
    readonly property var steps: [openWidth, Metrics.module * 2, Metrics.module * 1.5, Metrics.module, Metrics.l, Metrics.m, Metrics.s, 0]
    readonly property var bars: Logic.bars(order.length, at, field.width, Metrics.xs, steps)

    function takeFocus(): void { field.forceActiveFocus(); }
    function choose(i: int): void {
        const path = order[Math.max(0, Math.min(order.length - 1, i))] ?? "";
        if (!path || path === chosen) return;
        touched = true;
        chosen = path;
        settle.restart();
    }
    function keep(): void { if (!order.length) return; kept = true; Wallpapers.save(chosen || order[0]); Panels.close(); }
    Component.onCompleted: { chosen = Wallpapers.saved; near = index; Tones.look(); }
    Component.onDestruction: if (!kept) Wallpapers.preview = ""
    Connections { target: Panels; function onActiveChanged(): void { if (Panels.active !== "wallpaper" && !root.kept) { settle.stop(); Wallpapers.preview = ""; } } }
    // Passing over many pictures should not load each of them on the desktop.
    Timer { id: settle; interval: Motion.settle; onTriggered: Wallpapers.preview = root.chosen }

    Item {
        id: head
        width: parent.width
        height: Metrics.row
        Display { anchors { left: parent.left; leftMargin: Metrics.rowInset; right: hint.left; rightMargin: Metrics.l; verticalCenter: parent.verticalCenter } font.pixelSize: Fonts.heading; elide: Text.ElideRight; textFormat: Text.PlainText
            text: root.order.length ? (root.order[root.index] ?? "").replace(/^.*\//, "").replace(/\.\w+$/, "").replace(/[_-]+/g, " ") : I18n.t("wallpaper.none", Wallpapers.folder) }
        Label { id: hint; anchors { right: count.left; rightMargin: Metrics.l; verticalCenter: parent.verticalCenter } text: I18n.t("wallpaper.hint"); color: Colors.muted }
        Label { id: count; anchors { right: parent.right; rightMargin: Metrics.rowInset; verticalCenter: parent.verticalCenter } text: `${root.order.length ? root.index + 1 : 0} / ${root.order.length}`; strong: true }
    }
    Item {
        id: field
        anchors { left: parent.left; right: parent.right; top: head.bottom; bottom: parent.bottom; topMargin: Metrics.s }
        focus: true
        Accessible.role: Accessible.List
        Accessible.name: I18n.t("key.wallpaper")
        Keys.onLeftPressed: root.choose(root.index - 1)
        Keys.onRightPressed: root.choose(root.index + 1)
        Keys.onReturnPressed: root.keep()
        Keys.onEnterPressed: root.keep()
        Keys.onPressed: event => {
            const to = ({ [Qt.Key_Home]: 0, [Qt.Key_End]: root.order.length - 1, [Qt.Key_PageUp]: root.index - 10, [Qt.Key_PageDown]: root.index + 10 })[event.key];
            if (to !== undefined) { event.accepted = true; root.choose(to); }
        }
        readonly property int corner: Metrics.inside(Metrics.radiusSlab, Metrics.loose ? Metrics.s : Metrics.pad)

        ClippingRectangle { anchors.fill: parent; radius: field.corner; color: "transparent"
        Repeater {
            model: root.order.length
            Item {
                id: bar
                required property int index
                readonly property string path: root.order[index] ?? ""
                readonly property var spot: root.bars[index] ?? { x: 0, w: 0 }
                readonly property bool close: Math.abs(index - root.near) < root.steps.length
                x: spot.x
                width: spot.w
                height: field.height
                visible: width > 0
                readonly property color tone: Logic.paint(Tones.tones[path]?.tone) || Colors.inkRaised
                Rectangle { anchors.fill: parent; visible: !picture.item?.shown; radius: bar.close ? Math.min(width / 2, field.corner) : 0; color: bar.tone }
                Loader {
                    id: picture
                    anchors.fill: parent
                    active: bar.close
                    sourceComponent: ClippingRectangle {
                        readonly property bool shown: image.status === Image.Ready
                        radius: Math.min(width / 2, field.corner)
                        color: bar.tone
                        // As wide as when it is open, so nothing is loaded again on the way there.
                        Image { id: image; anchors.centerIn: parent; width: root.openWidth; height: parent.height; source: Paths.url(bar.path); sourceSize: Qt.size(width, height); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                    }
                }
            }
        }
        }
        HoverHandler {
            id: pointer
            property point last: Qt.point(-1, -1)
            // The panel may open under a pointer that lies still; only a move chooses.
            onPointChanged: {
                const p = point.position, moved = last.x >= 0 && Math.abs(p.x - last.x) + Math.abs(p.y - last.y) > 1;
                if (moved || last.x < 0) last = p;
                if (moved) root.choose(Math.floor(p.x / field.width * root.order.length));
            }
        }
        TapHandler { onTapped: root.keep() }
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            property real rest: 0
            onWheel: event => {
                rest -= (event.angleDelta.y || event.angleDelta.x) / 120;
                const whole = Math.trunc(rest);
                if (whole) { rest -= whole; root.choose(root.index + whole); }
            }
        }
    }
}
