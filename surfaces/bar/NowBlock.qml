import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

// The song while one plays, otherwise the focused window's title.
BarButton {
    id: root
    required property bool focusedHere
    required property int largest
    readonly property bool song: Media.playing && !!Media.title
    readonly property string title: song ? Media.title : focusedHere && Config.values["bar.showTitle"] ? Workspaces.title : ""
    readonly property int room: largest - Metrics.m * 2 - (song ? Metrics.cell + Metrics.s : 0)
    enabled: song
    name: title
    inset: 0
    opens: song ? "music" : ""

    ClippingRectangle {
        visible: root.song
        width: Metrics.cell
        height: Metrics.cell
        radius: Metrics.radiusCell
        anchors.verticalCenter: parent.verticalCenter
        color: Colors.inkRaised
        Icon { anchors.centerIn: parent; name: "music"; color: Colors.muted; visible: art.status !== Image.Ready }
        Image { id: art; anchors.fill: parent; source: root.song ? Media.cover : ""; sourceSize: Qt.size(width * 2, height * 2); fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }
    // Quieter than the clock and the numbers: it is read, not glanced at.
    Label {
        anchors.verticalCenter: parent.verticalCenter
        leftPadding: root.song ? Metrics.xs : Metrics.m
        rightPadding: Metrics.m
        width: Math.max(0, Math.min(implicitWidth, root.room))
        text: root.title
        color: root.on ? root.ink : root.song ? Colors.paper : Colors.muted
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font.pixelSize: Metrics.inBar(17)
    }
}
