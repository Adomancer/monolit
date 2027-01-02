import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme
import "../../logic/capture.mjs" as Logic

// Drag for an area, click for a window, Enter for the whole screen.
PanelWindow {
    id: root
    screen: Quickshell.screens.find(s => s.name === Capture.monitor) ?? Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Colors.ink
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "monolit-capture"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    readonly property var place: Hyprland.monitorFor(screen)
    property var chosen: null
    readonly property var windows: Hyprland.toplevels.values.filter(t => t.workspace && t.workspace === place?.activeWorkspace && t.lastIpcObject?.at).map(t => {
        const o = t.lastIpcObject;
        return { x: o.at[0] - place.x, y: o.at[1] - place.y, w: o.size[0], h: o.size[1], floating: !!o.floating, focus: o.focusHistoryID ?? 0 };
    })
    Component.onCompleted: { Hyprland.refreshToplevels(); keys.forceActiveFocus(); }

    function take(area: var): void {
        if (Capture.action === "record") {
            const global = area ? { x: area.x + place.x, y: area.y + place.y, w: area.w, h: area.h } : null, name = Capture.monitor;
            Capture.cancel();
            Capture.record(global, name);
            return;
        }
        const r = area ?? { x: 0, y: 0, w: width, h: height };
        const scale = picture.implicitWidth / width;
        cut.sourceClipRect = Qt.rect(Math.round(r.x * scale), Math.round(r.y * scale), Math.round(r.w * scale), Math.round(r.h * scale));
        cut.width = r.w; cut.height = r.h;
        const path = Capture.target();
        folder.path = path;
        cut.source = Capture.frozen;
    }
    function save(): void {
        cut.grabToImage(result => {
            const ok = result.saveToFile(folder.path);
            const path = folder.path;
            Capture.cancel();
            if (ok) Capture.finish(path); else Capture.say(I18n.t("capture.failed"), path, "");
        }, Qt.size(cut.sourceClipRect.width, cut.sourceClipRect.height));
    }
    Process {
        id: folder
        property string path
        command: ["sh", "-c", 'mkdir -p -- "$(dirname -- "$1")"', "sh", path]
        onExited: root.save()
    }
    // The chosen part at full resolution, kept behind the still.
    Image { id: cut; cache: false; smooth: false; onStatusChanged: if (status === Image.Ready && source.toString()) folder.running = true }
    Image { id: picture; anchors.fill: parent; source: Capture.frozen; cache: false; smooth: false }

    readonly property var shown: drag.pressed && drag.area ? drag.area : chosen
    component Shade: Rectangle { color: Qt.alpha(Colors.ink, .6) }
    Shade { width: root.width; height: root.shown?.y ?? root.height }
    Shade { visible: !!root.shown; y: (root.shown?.y ?? 0) + (root.shown?.h ?? 0); width: root.width; height: root.height - y }
    Shade { visible: !!root.shown; y: root.shown?.y ?? 0; width: root.shown?.x ?? 0; height: root.shown?.h ?? 0 }
    Shade { visible: !!root.shown; y: root.shown?.y ?? 0; x: (root.shown?.x ?? 0) + (root.shown?.w ?? 0); width: root.width - x; height: root.shown?.h ?? 0 }
    Rectangle { visible: !!root.shown; x: (root.shown?.x ?? 0) - border.width; y: (root.shown?.y ?? 0) - border.width; width: (root.shown?.w ?? 0) + border.width * 2; height: (root.shown?.h ?? 0) + border.width * 2; color: "transparent"; border { width: Metrics.gap; color: Colors.accent } }

    Item {
        id: keys
        focus: true
        Keys.onEscapePressed: Capture.cancel()
        Keys.onReturnPressed: { Capture.block = false; root.take(null); }
        Keys.onEnterPressed: { Capture.block = false; root.take(null); }
        Keys.onTabPressed: { const all = ["picture", "text", "record"]; Capture.action = all[(all.indexOf(Capture.action) + 1) % 3]; }
    }
    MouseArea {
        id: drag
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.CrossCursor
        property point from
        property var area: null
        onPressed: mouse => { from = Qt.point(mouse.x, mouse.y); area = null; }
        onPositionChanged: mouse => {
            if (pressed) area = Logic.area(from.x, from.y, mouse.x, mouse.y, width, height);
            else root.chosen = Logic.windowAt(root.windows, mouse.x, mouse.y);
        }
        onReleased: mouse => {
            Capture.block = !!area;
            const w = area ?? Logic.windowAt(root.windows, mouse.x, mouse.y);
            root.take(w ? Logic.area(w.x, w.y, w.x + w.w, w.y + w.h, width, height) : null);
        }
    }
    Rectangle {
        anchors { bottom: parent.bottom; bottomMargin: Metrics.margin; horizontalCenter: parent.horizontalCenter }
        visible: !drag.pressed
        width: tools.width + Metrics.s * 2
        height: tools.height + Metrics.s * 2
        radius: Metrics.radiusSlab
        bottomLeftRadius: Metrics.fused ? 0 : radius
        bottomRightRadius: bottomLeftRadius
        color: Colors.ink
        Row {
            id: tools
            x: Metrics.s
            y: Metrics.s
            spacing: Metrics.xs
            Item { width: Metrics.panel; height: Metrics.row; Label { anchors { left: parent.left; leftMargin: Metrics.l; verticalCenter: parent.verticalCenter } text: I18n.t("capture.hint"); color: Colors.muted } }
            ListRow { implicitWidth: Metrics.module * 5; icon: "camera"; name: I18n.t(Capture.editing ? "capture.edit" : "capture.picture"); on: Capture.action === "picture"; onClicked: { Capture.action = "picture"; keys.forceActiveFocus(); } }
            ListRow { implicitWidth: Metrics.module * 5; icon: "textScan"; name: I18n.t("capture.text"); on: Capture.action === "text"; onClicked: { Capture.action = "text"; keys.forceActiveFocus(); } }
            ListRow { implicitWidth: Metrics.module * 5; icon: "record"; name: I18n.t("capture.record"); on: Capture.action === "record"; onClicked: { Capture.action = "record"; keys.forceActiveFocus(); } }
        }
    }
    Display {
        visible: drag.pressed && !!drag.area
        x: Math.min(root.width - implicitWidth - Metrics.s, (drag.area?.x ?? 0))
        y: Math.max(Metrics.s, (drag.area?.y ?? 0) - implicitHeight - Metrics.s)
        text: `${drag.area?.w ?? 0} × ${drag.area?.h ?? 0}`
        font.pixelSize: Fonts.heading
    }
    Watched { name: "capture" }
}
