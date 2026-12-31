pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../logic/lyrics.mjs" as Logic

// Lyrics for the current song: a local .lrc, then the cache, then lrclib.net.
// Works only while `users` > 0, and wakes only when a line or word changes.
Singleton {
    id: root
    property int users: 0
    property var lines: []
    property string state: "idle"        // idle, loading, found, none, offline
    property int index: -1
    property real now: 0
    property var shifts: ({})
    readonly property var line: lines[index] ?? null
    readonly property string key: users > 0 && Media.title ? `${Media.artist}|${Media.title}` : ""
    readonly property real shift: shifts[key] ?? 0
    onKeyChanged: { lines = []; index = -1; state = key ? "loading" : "idle"; settle.restart(); }
    onShiftChanged: tick()
    onLinesChanged: tick()

    function nudge(by: real): void {
        if (!key) return;
        shifts = Object.assign({}, shifts, { [key]: Math.round((shift + by) * 10) / 10 });
        shiftFile.setText(JSON.stringify(shifts));
    }
    function tick(): void {
        wake.stop();
        if (!lines.length || !Media.player) return;
        now = Media.player.position + shift;
        index = Logic.lineAt(lines, now);
        const wait = Media.playing ? Logic.nextChange(lines, now) : null;
        // Late by a millisecond is better than waking twice.
        if (wait !== null) { wake.interval = Math.max(1, Math.ceil(wait * 1000 / Math.max(.1, Media.player.rate))) + 1; wake.start(); }
    }
    function use(song: string, found: var, state: string): void {
        if (song !== key) return;
        root.state = found.length ? "found" : state;
        lines = found;
    }

    // Titles, artists and lengths arrive one after another.
    Timer { id: settle; interval: 350; onTriggered: if (root.key) local.look() }
    Timer { id: wake; onTriggered: root.tick() }
    Connections { target: Media; function onPlayingChanged(): void { root.tick(); } }
    Connections { target: root.lines.length ? Media.player : null; function onPositionChanged(): void { root.tick(); } }

    Process {
        id: local
        property string song
        function look(): void {
            if (running) { settle.restart(); return; }
            song = root.key;
            const file = String(Media.player?.metadata["xesam:url"] ?? ""), folder = Paths.expand(Config.values["lyrics.folder"]);
            const name = `${Media.artist} - ${Media.title}`.replace(/\//g, "_");
            command = ["sh", "-c", 'for f; do [ -f "$f" ] && [ -r "$f" ] && exec head -c 1000000 -- "$f"; done', "sh",
                file.startsWith("file://") ? decodeURIComponent(file.slice(7)).replace(/\.\w+$/, ".lrc") : "",
                folder ? `${folder}/${name}.lrc` : "", cache.pathFor(song)];
            running = true;
        }
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text) { online.get(local.song); return; }
                if (!text.startsWith("{")) { root.use(local.song, Logic.parseLrc(text), "none"); return; }
                try {
                    const entry = JSON.parse(text);
                    if (entry.none && Date.now() - entry.none > 7 * 864e5) online.get(local.song);
                    else root.use(local.song, Logic.fromEntry(entry), "none");
                } catch (e) { online.get(local.song); }
            }
        }
    }
    FileView {
        id: cache
        preload: false
        printErrors: false
        function pathFor(song: string): string { return `${Paths.cache}/lyrics/${Qt.md5(song)}.json`; }
        function put(song: string, entry: var): void { path = pathFor(song); setText(JSON.stringify(entry)); }
    }
    FileView {
        id: shiftFile
        path: `${Paths.state}/lyrics-shift.json`
        printErrors: false
        onLoaded: try { root.shifts = JSON.parse(text()); } catch (e) { console.warn("lyrics-shift.json is unreadable, starting over"); }
    }
    QtObject {
        id: online
        function get(song: string): void {
            if (song !== root.key) return;
            if (!Config.values["lyrics.online"]) { root.state = "none"; return; }
            const length = Media.length, request = new XMLHttpRequest();
            request.onreadystatechange = () => {
                if (request.readyState !== XMLHttpRequest.DONE) return;
                if (request.status !== 200) { root.use(song, [], "offline"); return; }
                let entry = null;
                try { entry = Logic.choose(JSON.parse(request.responseText), length); } catch (e) { console.warn("lyrics:", e); }
                cache.put(song, entry ? { hasWordSync: entry.hasWordSync, lyricsfile: entry.hasWordSync ? entry.lyricsfile : undefined, syncedLyrics: entry.syncedLyrics } : { none: Date.now() });
                root.use(song, entry ? Logic.fromEntry(entry) : [], "none");
            };
            request.open("GET", `https://lrclib.net/api/search?track_name=${encodeURIComponent(Media.title)}&artist_name=${encodeURIComponent(Media.artist)}`);
            request.send();
        }
    }
}
