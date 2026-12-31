import QtQuick
import Quickshell.Widgets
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

    function skip(steps: int): void { Media.seekTo(Math.max(0, Math.min(1, Media.progress + steps * 5 / Media.length))); }

    ClippingRectangle {
        width: Metrics.column
        height: Metrics.module * (Metrics.loose ? 10 : 9)
        radius: Metrics.radius
        color: Colors.block
        Icon { anchors.centerIn: parent; name: "music"; color: Colors.muted; font.pixelSize: Fonts.huge; visible: art.status !== Image.Ready }
        Image { id: art; anchors.fill: parent; source: Media.cover; sourceSize: Qt.size(Metrics.panel, Metrics.panel); fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }
    Group { visible: !Media.player; Note { text: I18n.t("music.nothing") } }
    Stone {
        visible: !!Media.player
        color: Metrics.loose ? Colors.block : "transparent"
        implicitHeight: song.height + (seek.visible ? seek.height + Metrics.gap : 0)
        Column {
            id: song
            x: Metrics.inset
            width: parent.width - Metrics.inset * 2
            topPadding: Metrics.m
            bottomPadding: Metrics.m
            // As large as one line allows; a long title falls back to two lines.
            Display {
                id: title
                width: parent.width
                text: Media.title || I18n.t("music.unknown")
                textFormat: Text.PlainText
                font.pixelSize: Math.max(Fonts.heading, Math.min(Fonts.hero, Math.floor(Fonts.heading * (width - Metrics.s) / Math.max(1, line.advanceWidth))))
                wrapMode: Text.Wrap; maximumLineCount: 2; lineHeight: Fonts.tight; elide: Text.ElideRight
                TextMetrics { id: line; text: title.text.toUpperCase(); font { family: Fonts.display; variableAxes: Fonts.black; pixelSize: Fonts.heading } }
            }
            Item {
                width: parent.width
                height: time.implicitHeight
                Label { anchors { left: parent.left; right: time.left; rightMargin: Metrics.m } text: Media.artist; textFormat: Text.PlainText; elide: Text.ElideRight; color: Colors.muted }
                Label { id: time; anchors.right: parent.right; visible: seek.visible; strong: true; text: `${Time.clock(Media.player?.position ?? 0)} / ${Time.clock(Media.length)}` }
            }
        }
        Track {
            id: seek
            visible: Metrics.loose && Media.length > 0
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: Metrics.gap }
            fill: Media.progress
            LevelInput {
                anchors.fill: parent
                id: finger
                inset: parent.height / 2
                onMoved: f => Media.seekTo(f)
                onStepped: d => root.skip(d)
            }
            FocusRing { visible: finger.ringed }
        }
    }
    LevelRow {
        visible: !Metrics.loose && Media.length > 0
        name: Time.clock(Media.player?.position ?? 0)
        value: Time.clock(Media.length)
        nameWidth: Metrics.xxl
        fill: Media.progress
        onMoved: f => Media.seekTo(f)
        onStepped: d => root.skip(d)
    }
    Row {
        visible: !!Media.player
        spacing: Metrics.gap
        component Control: Press {
            property string icon
            property bool main: false
            base: main ? Colors.accent : Colors.block
            width: main ? Metrics.quarter * 2 + Metrics.gap : Metrics.quarter
            height: Metrics.module * 2
            radius: Metrics.loose ? Metrics.pill(height) : Math.min(Metrics.radius, height / 2)
            Icon { anchors.centerIn: parent; name: parent.icon; font.pixelSize: parent.main ? Fonts.heading : Fonts.large; color: parent.main ? Colors.onAccent : parent.enabled ? Colors.paper : Colors.muted }
        }
        Control { name: "previous"; icon: "skipBack"; enabled: Media.player?.canGoPrevious ?? false; onClicked: Media.previous() }
        Control { name: "play or pause"; icon: Media.playing ? "pause" : "play"; main: true; onClicked: Media.toggle() }
        Control { name: "next"; icon: "skipForward"; enabled: Media.player?.canGoNext ?? false; onClicked: Media.next() }
    }
    Group { visible: !!Media.player && Lyrics.state !== "found"; Note { text: I18n.t(Lyrics.state === "offline" ? "lyrics.offline" : Lyrics.state === "none" ? "lyrics.none" : "lyrics.loading") } }
    Stone {
        id: lyrics
        visible: Lyrics.state === "found"
        clip: true
        color: Metrics.loose ? Colors.block : "transparent"
        height: Metrics.loose ? Math.max(Metrics.block, root.height - y - Metrics.gap) : Metrics.m + Metrics.tile + Metrics.module * 4
        Repeater {
            // The line being sung and the ones around it. Click one to jump there.
            model: visible ? 5 : 0
            Item {
                id: row
                required property int index
                readonly property int at: Lyrics.index + index - 1
                readonly property var line: Lyrics.lines[at] ?? null
                readonly property bool current: index === 1
                visible: y + height <= lyrics.height     // no half lines
                width: Metrics.column
                height: current ? Metrics.tile : Metrics.module
                y: Metrics.m + (index === 0 ? 0 : Metrics.module + (current ? 0 : Metrics.tile + (index - 2) * Metrics.module))
                LyricLine {
                    anchors { fill: parent; leftMargin: Metrics.inset; rightMargin: Metrics.inset }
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
