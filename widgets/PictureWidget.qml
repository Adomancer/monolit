import QtQuick
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    readonly property string path: Paths.expand(info.options.path ?? "")
    visible: sample || picture.status === Image.Ready
    Rectangle { anchors.fill: parent; color: Colors.inkRaised; visible: picture.status !== Image.Ready; Icon { anchors.centerIn: parent; name: "image"; color: Colors.muted; font.pixelSize: Fonts.heading } }
    Image { id: picture; anchors.fill: parent; source: Paths.url(root.path); sourceSize: Qt.size(width, height); fillMode: root.style === "whole" ? Image.PreserveAspectFit : Image.PreserveAspectCrop; asynchronous: true }
}
