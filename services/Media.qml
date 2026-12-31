pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

// The player that matters: the one playing, else the last one that did. It keeps a clock of its own, because
// Firefox rounds the position to whole seconds and sometimes leaves it out.
Singleton {
    id: root
    property MprisPlayer last: null
    readonly property var players: Mpris.players.values
    readonly property MprisPlayer player: players.find(p => p.isPlaying) ?? (players.includes(last) ? last : players[0] ?? null)
    onPlayerChanged: if (player) last = player
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string cover: player?.trackArtUrl ?? ""
    readonly property string song: player ? `${artist}|${title}` : ""

    // 0 = not known. Firefox may stop reporting it halfway, so the last one of this song is held.
    readonly property real reported: player?.lengthSupported ? player.length : 0
    property real held: 0
    readonly property real length: reported || held

    // The last known position (base, at baseTime) plus the time that has passed since.
    property real base: 0
    property double baseTime: Date.now()
    property double now: Date.now()
    property bool estimated: true         // no exact position yet: counted from when the song began
    readonly property real clock: base + (playing ? Math.max(0, now - baseTime) / 1000 : 0)
    readonly property real position: Math.max(0, length > 0 ? Math.min(clock, length) : clock)
    readonly property real progress: length > 0 ? position / length : 0
    property int users: 0                 // of the position, for the ticking clock
    signal anchored()                     // the song was moved, paused or measured again

    function anchor(seconds: real): void { baseTime = now = Date.now(); base = Math.max(0, seconds); anchored(); }
    // The position at this very moment. Not for bindings.
    function exact(): real {
        const t = base + (playing ? Math.max(0, Date.now() - baseTime) / 1000 : 0);
        return length > 0 ? Math.min(t, length) : t;
    }
    function seek(seconds: real): void { if (player?.canSeek) player.position = seconds; anchor(seconds); }
    function seekTo(f: real): void { if (player?.canSeek && length > 0) seek(f * length); }
    function toggle(): void { if (player?.canTogglePlaying) player.togglePlaying(); }
    function next(): void { if (player?.canGoNext) player.next(); }
    function previous(): void { if (player?.canGoPrevious) player.previous(); }

    onReportedChanged: if (reported > 0) held = reported
    onSongChanged: {
        held = 0;
        estimated = true;
        anchor(0);
        // Once everything about the new song has arrived. It may have been going before the shell started.
        Qt.callLater(() => { held = reported; if (reported > 0 && player.position > 1.5) anchor(player.position); });
    }
    // `clock` already uses the new value of playing, so the time that passed is added here.
    onPlayingChanged: anchor(playing ? base : base + (Date.now() - baseTime) / 1000)
    Connections {
        target: root.player
        function onPositionChanged(): void { const p = root.player?.position ?? 0; if (p > 1.5 && Math.abs(p - root.exact()) > 1.5) root.anchor(p); }
    }
    Timer { interval: 1000; repeat: true; triggeredOnStart: true; running: root.playing && root.users > 0; onTriggered: root.now = Date.now() }
    Variants {
        model: root.playing && (root.users > 0 || Lyrics.users > 0) ? [root.player.dbusName] : []
        Process {
            required property string modelData
            command: ["setpriv", "--pdeathsig", "TERM", Quickshell.shellPath("tools/playhead.sh"), modelData]
            running: true
            stdout: SplitParser {
                onRead: line => {
                    const [kind, us] = line.split(" "), p = Number(us) / 1e6;
                    if (kind === "exact") { root.estimated = false; root.anchor(p); }
                    else if (Math.abs(p - root.exact()) > 1) root.anchor(p);
                }
            }
        }
    }
}
