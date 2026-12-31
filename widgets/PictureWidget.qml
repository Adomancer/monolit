import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    readonly property string path: Paths.expand(info.options.path ?? "")
    visible: sample || picture.status === Image.Ready
    Stone { anchors.fill: parent; visible: picture.status !== Image.Ready; Icon { anchors.centerIn: parent; name: "image"; color: Colors.muted; font.pixelSize: Fonts.heading } }
    ClippingRectangle {
        anchors.fill: parent
        radius: root.style === "whole" ? 0 : Metrics.radius
        color: "transparent"
        Image { id: picture; anchors.fill: parent; source: Paths.url(root.path); sourceSize: Qt.size(width, height); fillMode: root.style === "whole" ? Image.PreserveAspectFit : Image.PreserveAspectCrop; asynchronous: true }
    }
}
