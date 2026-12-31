import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

Widget {
    id: root
    visible: sample || !!Media.player
    readonly property string title: Media.title || (Media.player ? I18n.t("music.unknown") : I18n.t("action.music"))

    component Cover: ClippingRectangle {
        radius: Math.min(Metrics.radius, height / 2)
        color: Colors.inkRaised
        Icon { anchors.centerIn: parent; name: "music"; color: Colors.muted; font.pixelSize: Fonts.large; visible: art.status !== Image.Ready }
        Image { id: art; anchors.fill: parent; source: Media.cover; sourceSize: Qt.size(width * 2, height * 2); fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }
    component Controls: Row {
        id: controls
        property int cell: Metrics.module
        Repeater {
            model: [{ icon: "skipBack", run: () => Media.previous() }, { icon: Media.playing ? "pause" : "play", run: () => Media.toggle() }, { icon: "skipForward", run: () => Media.next() }]
            Press { required property var modelData; name: modelData.icon; base: "transparent"; width: controls.cell; height: controls.height; onClicked: modelData.run(); Icon { anchors.centerIn: parent; name: parent.modelData.icon } }
        }
    }
    Stone {
        anchors.fill: parent
        visible: root.style === "strip"
        color: Colors.ink
        Cover { id: small; x: Metrics.s; y: Metrics.s; width: height; height: parent.height - Metrics.s * 2; radius: Math.min(Metrics.radiusInner, height / 2) }
        Column {
            anchors { left: small.right; leftMargin: Metrics.m; right: buttons.left; rightMargin: Metrics.s; verticalCenter: parent.verticalCenter }
            Label { width: parent.width; text: root.title; textFormat: Text.PlainText; strong: true; elide: Text.ElideRight }
            Label { width: parent.width; text: Media.artist; textFormat: Text.PlainText; elide: Text.ElideRight; color: Colors.muted; visible: text }
        }
        Controls { id: buttons; anchors { right: parent.right; rightMargin: Metrics.m } height: parent.height }
    }
    Item {
        anchors.fill: parent
        visible: root.style === "cover"
        Cover { anchors.fill: parent }
        Stone {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: Metrics.s }
            height: Metrics.module * 2
            color: Colors.ink
            Display { anchors { left: parent.left; leftMargin: Metrics.l; right: more.left; verticalCenter: parent.verticalCenter } text: root.title; textFormat: Text.PlainText; font.pixelSize: Fonts.large; elide: Text.ElideRight }
            Controls { id: more; visible: root.width >= Metrics.tile * 2; width: visible ? implicitWidth : 0; anchors.right: parent.right; height: parent.height }
        }
    }
}
