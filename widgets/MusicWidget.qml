import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

// The song and its buttons: beside a small cover, or under a large one.
Widget {
    id: root
    visible: sample || !!Media.player
    pad: Metrics.s
    readonly property bool tall: style === "cover" && body.height >= Metrics.xxl * 2 + Metrics.s
    readonly property int line: Math.min(body.height, Metrics.xxl + Metrics.s)

    ClippingRectangle {
        id: cover
        width: root.tall ? parent.width : root.line
        height: root.tall ? parent.height - root.line - Metrics.s : root.line
        y: root.tall ? 0 : Math.round((parent.height - height) / 2)
        radius: root.inner(root.pad)
        color: Colors.inkRaised
        Icon { anchors.centerIn: parent; name: "music"; color: Colors.muted; font.pixelSize: Fonts.large; visible: art.status !== Image.Ready }
        Image { id: art; anchors.fill: parent; source: Media.cover; sourceSize: Qt.size(width * 2, height * 2); fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }
    Item {
        anchors { left: root.tall ? parent.left : cover.right; leftMargin: root.tall ? Metrics.s : Metrics.snug; right: parent.right }
        y: root.tall ? parent.height - height : Math.round((parent.height - height) / 2)
        height: root.line
        Column {
            anchors { left: parent.left; right: buttons.left; rightMargin: Metrics.s; verticalCenter: parent.verticalCenter }
            Label { width: parent.width; text: Media.title || I18n.t(Media.player ? "music.unknown" : "action.music"); textFormat: Text.PlainText; strong: true; elide: Text.ElideRight }
            Label { width: parent.width; text: Media.artist; textFormat: Text.PlainText; elide: Text.ElideRight; color: Colors.muted; visible: text }
        }
        Row {
            id: buttons
            anchors { right: parent.right; rightMargin: Metrics.xs; verticalCenter: parent.verticalCenter }
            Repeater {
                model: [{ icon: "skipBack", run: () => Media.previous() }, { icon: Media.playing ? "pause" : "play", run: () => Media.toggle() }, { icon: "skipForward", run: () => Media.next() }]
                Press { required property var modelData; name: modelData.icon; base: "transparent"; width: Metrics.module; height: Metrics.module; radius: Metrics.pill(height); onClicked: modelData.run(); Icon { anchors.centerIn: parent; name: parent.modelData.icon } }
            }
        }
    }
}
