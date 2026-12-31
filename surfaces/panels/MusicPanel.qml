import QtQuick
import qs.components
import qs.services
import qs.theme
import qs.widgets
import "../../logic/time.mjs" as Time

Page {
    id: root
    Component.onCompleted: Lyrics.users++
    Component.onDestruction: Lyrics.users--
    // One reading per second is enough for a clock, and nothing animates in between.
    Timer { interval: 1000; repeat: true; running: Media.playing; triggeredOnStart: true; onTriggered: Media.refresh() }

    Rectangle {
        width: Metrics.panel
        height: Metrics.module * 8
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
    Note { visible: !!Media.player && Lyrics.state !== "found"; text: I18n.t(Lyrics.state === "offline" ? "lyrics.offline" : Lyrics.state === "none" ? "lyrics.none" : "lyrics.loading") }
    Item {
        visible: Lyrics.state === "found"
        width: Metrics.panel
        height: Math.max(Metrics.block, root.height - y)
        Repeater {
            // The line being sung and the ones around it. Click one to jump there.
            model: visible ? 5 : 0
            Item {
                id: row
                required property int index
                readonly property int at: Lyrics.index + index - 1
                readonly property var line: Lyrics.lines[at] ?? null
                readonly property bool current: index === 1
                width: Metrics.panel
                height: current ? Metrics.tile : Metrics.module
                y: Metrics.m + (index === 0 ? 0 : Metrics.module + (current ? 0 : Metrics.tile + (index - 2) * Metrics.module))
                LyricLine {
                    anchors { fill: parent; leftMargin: Metrics.l; rightMargin: Metrics.l }
                    words: row.line?.words ?? (row.line?.text ?? "").split(/\s+/).filter(w => w).map(text => ({ text, start: 0, end: 0 }))
                    timed: row.current && !!row.line?.words
                    now: Lyrics.now
                    sung: row.current ? Colors.paper : Colors.muted
                    waiting: Colors.muted
                    active: Colors.accent
                    alignY: .5
                    largest: row.current ? Fonts.hero : Fonts.large
                }
                TapHandler { enabled: !!row.line; onTapped: Media.seekTo((row.line.time - Lyrics.shift) / Math.max(1, Media.length)) }
            }
        }
    }
}
