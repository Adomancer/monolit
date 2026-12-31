import QtQuick
import Quickshell
import qs.services
import "../logic/ground.mjs" as Ground

// The average colour of one part of the wallpaper.
Item {
    id: root
    required property var spot
    property bool bright: false
    ColorQuantizer {
        source: Paths.url(Wallpapers.shown)
        depth: 0
        rescaleSize: 16
        imageRect: Qt.rect(root.spot.x, root.spot.y, root.spot.w, root.spot.h)
        onColorsChanged: if (colors.length) root.bright = Ground.isBright(colors[0].r, colors[0].g, colors[0].b)
    }
}
