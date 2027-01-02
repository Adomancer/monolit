import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme
import qs.widgets
import "../../logic/time.mjs" as Time

Page {
    id: root
    Component.onCompleted: { Lyrics.users++; Media.users++; }
    Component.onDestruction: { Lyrics.users--; Media.users--; }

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
                Label { id: time; anchors.right: parent.right; visible: seek.visible; strong: true; text: `${Time.clock(Media.position)} / ${Time.clock(Media.length)}` }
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
        name: Time.clock(Media.position)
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
            Icon { anchors.centerIn: parent; name: parent.icon; font.pixelSize: parent.main ? Fonts.heading : Fonts.large; color: parent.main ? Colors.accentInk : parent.enabled ? Colors.paper : Colors.muted }
        }
        Control { name: "previous"; icon: "skipBack"; enabled: Media.player?.canGoPrevious ?? false; onClicked: Media.previous() }
        Control { name: "play or pause"; icon: Media.playing ? "pause" : "play"; main: true; onClicked: Media.toggle() }
        Control { name: "next"; icon: "skipForward"; enabled: Media.player?.canGoNext ?? false; onClicked: Media.next() }
    }
    Group { visible: !!Media.player && !["found", "plain"].includes(Lyrics.state); Note { text: I18n.t(Lyrics.state === "offline" ? "lyrics.offline" : Lyrics.state === "none" ? "lyrics.none" : "lyrics.loading") } }
    Stone {
        id: lyrics
        visible: Lyrics.state === "found"
        clip: true
        color: Metrics.loose ? Colors.block : "transparent"
        height: Metrics.loose ? Math.max(Metrics.block, root.height - y - Metrics.gap) : Metrics.m + Metrics.tile + Metrics.module * 4
        LyricRows { anchors { fill: parent; topMargin: Metrics.m } inset: Metrics.inset }
        HoverHandler { id: over }
        // Moves the lyrics when a video starts late. Shows only under the pointer.
        Rectangle {
            visible: over.hovered
            anchors { right: parent.right; top: parent.top; margins: Metrics.gap }
            width: shift.width + Metrics.xs * 2
            height: Metrics.module
            radius: Metrics.pill(height)
            color: Metrics.loose ? Colors.inkRaised : Colors.lift(Colors.inkRaised)
            Row {
                id: shift
                x: Metrics.xs
                height: parent.height
                component Nudge: Press { property string icon; anchors.verticalCenter: parent.verticalCenter; base: "transparent"; height: Metrics.module - Metrics.xs * 2; width: height; radius: Metrics.pill(height); Icon { anchors.centerIn: parent; name: parent.icon; font.pixelSize: Fonts.title } }
                Nudge { name: I18n.t("lyrics.later"); icon: "caretLeft"; onClicked: Lyrics.nudge(-.2) }
                Label { anchors.verticalCenter: parent.verticalCenter; leftPadding: Metrics.s; rightPadding: Metrics.s; font.pixelSize: Fonts.small; text: Media.estimated ? I18n.t("lyrics.click") : Lyrics.shift === 0 ? I18n.t("lyrics.timing") : `${Lyrics.shift > 0 ? "+" : "−"}${Math.abs(Lyrics.shift)} s` }
                Nudge { name: I18n.t("lyrics.earlier"); icon: "caretRight"; onClicked: Lyrics.nudge(.2) }
            }
        }
    }
    // Lyrics without times.
    Stone {
        visible: Lyrics.state === "plain"
        color: Metrics.loose ? Colors.block : "transparent"
        height: text.height + Metrics.m * 2
        Label { id: text; x: Metrics.inset; y: Metrics.m; width: parent.width - Metrics.inset * 2; text: Lyrics.plain.join("\n"); textFormat: Text.PlainText; wrapMode: Text.Wrap; color: Colors.muted; lineHeight: 1.3 }
    }
}
