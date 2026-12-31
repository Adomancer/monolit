import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components

// The icon of a result: the app's own picture, else a glyph.
Item {
    id: root
    property var item
    property int size
    property color ink
    width: size
    height: size
    readonly property string path: item?.picture ? Quickshell.iconPath(item.picture, true) : ""
    IconImage { anchors.fill: parent; source: root.path; visible: root.path }
    Icon { anchors.centerIn: parent; visible: !root.path; name: root.item?.icon ?? "appWindow"; color: root.ink; font.pixelSize: Math.round(root.size * .8) }
}
