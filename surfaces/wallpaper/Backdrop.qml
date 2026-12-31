import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme
import qs.widgets

// The desktop picture. A new one wipes in from the left with a hard edge, then the old one is freed.
PanelWindow {
    id: root
    required property ShellScreen modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Colors.ink
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "monolit-backdrop"

    readonly property string wanted: Paths.url(Wallpapers.shown)
    onWantedChanged: load()
    Component.onCompleted: load()
    function load(): void {
        if (wipe.running) wipe.complete();
        if (wanted === under.source.toString()) { over.source = ""; return; }
        over.source = wanted;
    }

    component Picture: Image {
        width: root.width
        height: root.height
        sourceSize: Qt.size(root.width * root.devicePixelRatio, root.height * root.devicePixelRatio)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
    }
    Picture { id: under; asynchronous: false }
    Item {
        id: window
        height: parent.height
        width: 0
        clip: true
        Picture {
            id: over
            onStatusChanged: {
                if (status === Image.Ready) wipe.restart();
                else if (status === Image.Error) console.warn("wallpaper could not be loaded");
            }
        }
        Move {
            id: wipe
            target: window; property: "width"; from: 0; to: root.width; duration: Motion.line
            // Same source and size, so the picture comes from the cache and nothing flashes.
            onFinished: { under.source = over.source; window.width = 0; over.source = ""; }
        }
    }
    WidgetCanvas {
        anchors.fill: parent
        widgets: Layouts.layout.desktop
        // Cards and panels are the same black, so a card under an open panel goes away instead of melting into it.
        readonly property bool beneath: Panels.monitor === root.modelData?.name && (Panels.onRight || Panels.onLeft)
        readonly property int reach: Metrics.panel + Metrics.margin * 2
        covered: beneath ? Qt.rect(Panels.onRight ? width - reach : 0, 0, reach, height) : Qt.rect(0, 0, 0, 0)
    }
    Watched { name: "desktop" }
}
