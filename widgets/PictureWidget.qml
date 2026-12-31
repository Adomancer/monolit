import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

// "fill" cuts the picture to the card; "whole" shows all of it on the card.
Widget {
    id: root
    readonly property string path: Paths.expand(info.options.path ?? "")
    readonly property bool whole: style === "whole"
    visible: sample || picture.status === Image.Ready
    pad: whole ? Metrics.s : 0
    Icon { anchors.centerIn: parent; visible: picture.status !== Image.Ready; name: "image"; color: Colors.muted; font.pixelSize: Fonts.heading }
    ClippingRectangle {
        anchors.centerIn: parent
        width: root.whole && picture.status === Image.Ready ? picture.paintedWidth : parent.width
        height: root.whole && picture.status === Image.Ready ? picture.paintedHeight : parent.height
        radius: root.inner(root.pad)
        color: "transparent"
        Image { id: picture; anchors.centerIn: parent; width: root.body.width; height: root.body.height; source: Paths.url(root.path); sourceSize: Qt.size(width, height); fillMode: root.whole ? Image.PreserveAspectFit : Image.PreserveAspectCrop; asynchronous: true }
    }
}
