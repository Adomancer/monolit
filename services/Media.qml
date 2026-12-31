pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// The player that matters: the one playing, else the last one that did.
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
    readonly property real length: player?.lengthSupported ? player.length : 0
    readonly property real progress: length > 0 ? Math.min(1, (player?.position ?? 0) / length) : 0

    function toggle(): void { if (player?.canTogglePlaying) player.togglePlaying(); }
    function next(): void { if (player?.canGoNext) player.next(); }
    function previous(): void { if (player?.canGoPrevious) player.previous(); }
    function seekTo(f: real): void { if (player?.canSeek && length > 0) player.position = f * length; }
    // Players do not announce their position; whoever shows it asks for a fresh reading.
    function refresh(): void { player?.positionChanged(); }
}
