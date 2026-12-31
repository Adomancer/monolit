import QtQuick
import qs.components
import qs.services
import qs.theme
import "../../logic/time.mjs" as Time

Page {
    id: root
    // One reading per second is enough for a clock, and nothing animates in between.
    Timer { interval: 1000; repeat: true; running: Media.playing; triggeredOnStart: true; onTriggered: Media.refresh() }

    Rectangle {
        width: Metrics.panel
        height: Metrics.panel
        color: Colors.inkRaised
        Icon { anchors.centerIn: parent; name: "music"; color: Colors.muted; font.pixelSize: Fonts.huge; visible: art.status !== Image.Ready }
        Image { id: art; anchors.fill: parent; source: Media.cover; sourceSize: Qt.size(Metrics.panel, Metrics.panel); fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }
    Note { visible: !Media.player; text: I18n.t("music.nothing") }
    Column {
        visible: !!Media.player
        width: Metrics.panel
        padding: Metrics.l
        spacing: Metrics.xs
        Display { width: Metrics.panel - Metrics.l * 2; text: Media.title || I18n.t("music.unknown"); textFormat: Text.PlainText; font.pixelSize: Fonts.heading; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight }
        Label { width: Metrics.panel - Metrics.l * 2; text: Media.artist; textFormat: Text.PlainText; elide: Text.ElideRight; color: Colors.muted }
    }
    LevelRow {
        visible: Media.length > 0
        name: Time.clock(Media.player?.position ?? 0)
        value: Time.clock(Media.length)
        fill: Media.progress
        onMoved: f => Media.seekTo(f)
        onStepped: d => Media.seekTo(Math.max(0, Math.min(1, Media.progress + d * 5 / Media.length)))
    }
    Row {
        visible: !!Media.player
        spacing: Metrics.gap
        component Control: Press {
            property string icon
            property bool main: false
            base: main ? Colors.accent : Colors.inkRaised
            width: (Metrics.panel - Metrics.gap * 2) / 3
            height: Metrics.module * 2
            Icon { anchors.centerIn: parent; name: parent.icon; font.pixelSize: Fonts.large; color: parent.main ? Colors.onAccent : parent.enabled ? Colors.paper : Colors.muted }
        }
        Control { name: "previous"; icon: "skipBack"; enabled: Media.player?.canGoPrevious ?? false; onClicked: Media.previous() }
        Control { name: "play or pause"; icon: Media.playing ? "pause" : "play"; main: true; onClicked: Media.toggle() }
        Control { name: "next"; icon: "skipForward"; enabled: Media.player?.canGoNext ?? false; onClicked: Media.next() }
    }
}
