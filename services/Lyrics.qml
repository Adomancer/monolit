pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../logic/lyrics.mjs" as Logic
import "../logic/romanize.mjs" as Romanize

// Lyrics for the current song, the way me-shell finds them:
// 1. A .lrc file beside the song or in the lyrics folder, then the cache.
// 2. lrclib.net has many recordings of a song; the one whose length fits best is shown at once. Titles from YouTube
//    are cleaned first, then a few guesses are tried in turn.
// 3. NetEase has times per word, but for the album recording. They are moved to fit the lyrics of step 2, so the
//    words also fit a music video. If lrclib has nothing, NetEase's own lyrics are used.
// 4. Other scripts are spelled in Latin letters on this computer. Matching uses the original text (`source`);
//    `lines` and `plain` are what is shown.
// Works only while `users` > 0, and wakes only when the line changes.
Singleton {
    id: root
    property int users: 0
    property var lines: []               // [{ time, text, end?, words? }]
    property var plain: []               // lines without times, only when there are no timed ones
    property string state: "idle"        // idle, loading, found, plain, none, offline
    property int index: -1               // the line being sung; it changes a little early, so it never feels late
    readonly property real lead: .15
    readonly property bool available: lines.length > 0
    readonly property var line: lines[index] ?? null
    readonly property bool online: Config.values["lyrics.online"]
    readonly property bool words: Config.values["lyrics.words"]
    readonly property bool latin: Config.values["lyrics.latin"]
    readonly property int length: Media.length > 0 ? Math.max(1, Math.round(Media.length)) : 0
    readonly property string key: users > 0 && Media.title ? `${Media.song}|${length}` : ""
    property var shifts: ({})            // seconds the lyrics come earlier, per song
    readonly property real shift: shifts[Media.song] ?? 0

    property string song                 // whose lyrics are shown
    property string loadedKey
    property var source: ({ lines: [], plain: [] })
    readonly property bool timed: source.lines.length > 0
    property var match: null             // what lrclib found
    property var queue: []
    property bool failed: false
    property var next: null              // gets what the running program printed
    property var roman: ({})             // text: its Latin reading
    property var chunks: []              // still to be asked
    property string asked                // the song they belong to
    property var stored: null            // the last argument of store(), null = not stored

    // The position in the lyrics' own time. Not for bindings.
    function clock(): real { return Media.exact() + shift; }
    function sync(): void {
        wake.stop();
        const t = clock() + lead;
        index = Logic.indexAt(lines, t);
        const upcoming = lines[index + 1];
        if (upcoming && Media.playing && users > 0) { wake.interval = Math.max(1, Math.ceil((upcoming.time - t) * 1000)); wake.start(); }
    }
    function nudge(by: real): void {
        if (!Media.title) return;
        // The position itself is a guess: move the clock, not the lyrics of this song.
        if (Media.estimated) { Media.anchor(Media.exact() + by); return; }
        shifts = Object.assign({}, shifts, { [Media.song]: Math.round((shift + by) * 10) / 10 });
        shiftFile.setText(JSON.stringify(shifts));
    }
    // If the player does not obey, the clock still follows the line that was clicked.
    function seek(n: int): void { if (lines[n]) Media.seek(Math.max(0, lines[n].time - shift)); }

    function clear(): void { source = { lines: [], plain: [] }; roman = {}; stored = null; lines = []; plain = []; state = key ? "loading" : "idle"; }
    function show(found: var): void {
        source = { lines: found.lines, plain: found.lines.length ? [] : found.plain };
        romanize();
        state = timed ? "found" : source.plain.length ? "plain" : failed ? "offline" : "none";
        if (state === "offline") loadedKey = "";
    }
    // While readings are asked for, what is shown stays. Without the programs the original text is shown.
    function romanize(): void {
        if (romanizer.running) return;
        chunks = latin ? Romanize.missing(source, roman) : [];
        asked = song;
        askNext();
    }
    function askNext(): void {
        if (chunks.length) { romanizer.command = Romanize.command(chunks[0]); romanizer.running = true; return; }
        const shown = latin ? Romanize.convert(source, roman) : source;
        lines = shown.lines;
        plain = shown.plain;
    }
    // done = NetEase has been asked, so reading this again need not ask it.
    function store(done: bool): void {
        stored = done;
        const entry = JSON.stringify({ version: 2, words: done, length: match?.length ?? 0, artist: match?.artist ?? "", title: match?.title ?? "", lines: source.lines, plain: source.plain, roman });
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "${1%/*}" && printf %s "$2" > "$1.$$" && mv "$1.$$" "$1"', "sh", cacheFile(), entry]);
    }
    function cacheFile(): string { return `${Paths.cache}/lyrics/${Qt.md5(loadedKey)}.json`; }

    function run(command: var, then: var): void { next = then; fetcher.command = command; fetcher.running = true; }
    function get(url: string, args: var, then: var, more: var): void { run(["curl", "-fsS", "--max-time", "10", "-G", url].concat(more ?? ["-A", "monolit"], ...args.map(a => ["--data-urlencode", a])), text => { let data = null; try { data = JSON.parse(text); } catch (e) {} then(data); }); }

    function fetch(): void {
        // When the running program ends, it calls this again if the song has changed.
        if (!key || key === loadedKey || fetcher.running) return;
        loadedKey = key;
        failed = false;
        match = null;
        if (length > Logic.MAX_LENGTH) { clear(); state = "none"; return; }
        if (!available) state = "loading";
        queue = Logic.queries(Media.artist, Media.title);
        const file = String(Media.player?.metadata["xesam:url"] ?? ""), folder = Paths.expand(Config.values["lyrics.folder"]);
        run(["sh", "-c", 'for f; do [ -f "$f" ] && [ -r "$f" ] && exec head -c 4000000 -- "$f"; done', "sh",
            file.startsWith("file://") ? decodeURIComponent(file.slice(7)).replace(/\.\w+$/, ".lrc") : "",
            folder ? `${folder}/${`${Media.artist} - ${Media.title}`.replace(/\//g, "_")}.lrc` : "", cacheFile()], text => {
            let entry = null;
            if (text.startsWith("{")) try { entry = JSON.parse(text); } catch (e) {}
            else if (text) { show({ lines: Logic.withBreaks(Logic.parse(text)), plain: [] }); return; }
            if (entry?.version === 2) {
                match = entry.title ? entry : null;
                stored = entry.words;
                roman = entry.roman ?? {};
                show(entry);
                if (!entry.words && online) searchWords();
            } else if (online) searchNext();
            else show({ lines: [], plain: [] });
        });
    }
    function searchNext(): void {
        if (!queue.length) { searchWords(); return; }
        const query = queue[0];
        queue = queue.slice(1);
        get("https://lrclib.net/api/search", query.loose ? [`q=${query.q}`] : [`artist_name=${query.artist}`, `track_name=${query.title}`], data => {
            const found = Logic.pick(data, query, length);
            if (!found) { searchNext(); return; }
            match = found;
            const worded = found.worded ? Logic.parseLyricsFile(found.worded) : [];
            show({ lines: worded.length ? Logic.withBreaks(worded) : Logic.parse(found.synced), plain: found.synced || worded.length ? [] : found.plain.split(/\r?\n/) });
            store(false);
            searchWords();
        });
    }
    function netease(path: string, args: var, then: var): void { get(`https://music.163.com/api/${path}`, args, then, ["-A", "Mozilla/5.0", "-H", "Referer: https://music.163.com"]); }
    // Step 3. What is already shown never disappears because this fails.
    function searchWords(): void {
        const done = source.lines.some(l => l.words);
        // lrclib's title may be the title of the video, so the guesses from the player are tried too.
        const guesses = Logic.queries(Media.artist, Media.title).filter(q => !q.loose);
        if (match && !guesses.some(q => q.artist === match.artist && q.title === match.title)) guesses.unshift(match);
        if (!words || done || !guesses.length) {
            if (!match && !timed) show({ lines: [], plain: [] });
            else if (done) store(true);
            return;
        }
        const before = failed;
        failed = false;
        findSong(guesses.slice(0, 3), before);
    }
    function findSong(guesses: var, before: bool): void {
        const guess = guesses[0];
        netease("cloudsearch/pc", [`s=${guess.artist} ${guess.title}`, "type=1", "limit=10"], data => {
            const found = Logic.pickSong(data?.result?.songs, guess.artist, guess.title, length || match?.length || 0, timed);
            if (!found) { if (guesses.length > 1) findSong(guesses.slice(1), before); else finish(null, before); return; }
            netease("song/lyric/v1", [`id=${found.id}`, "lv=0", "yv=0", "tv=0", "kv=0", "rv=0"], d => {
                const worded = Logic.parseYrc(d?.yrc?.lyric), theirs = found.dt / 1000;
                if (timed && worded.length) {
                    // Their length fits the recording as well as lrclib's does: their times are more precise.
                    const keep = length > 0 && Math.abs(theirs - length) <= Math.min(2, Math.abs((match?.length || Infinity) - length) + 1);
                    finish(Logic.align(worded, source.lines, keep), before);
                } else if (!timed) finish(worded.length ? Logic.withBreaks(worded) : Logic.parse(d?.lrc?.lyric).filter(l => !Logic.isCredit(l.text)), before);
                else finish(null, before);
            });
        });
    }
    function finish(better: var, before: bool): void {
        const offline = failed;
        failed = offline || before;
        if (better?.length) show({ lines: better, plain: [] });
        else if (!match) show({ lines: [], plain: [] });
        // Without a network the answer is not final; what lrclib had is stored already.
        if ((state === "found" || state === "plain") && !offline) store(true);
    }

    onKeyChanged: {
        // If only the length became known, the lyrics stay until better ones arrive.
        if (Media.song !== song) { song = Media.song; loadedKey = ""; clear(); }
        settle.restart();
    }
    onUsersChanged: sync()
    onLinesChanged: sync()
    onShiftChanged: sync()
    onLatinChanged: romanize()
    onOnlineChanged: again()
    onWordsChanged: again()
    function again(): void { loadedKey = ""; settle.restart(); }
    Connections { target: Media; function onAnchored(): void { root.sync(); } }
    Timer { id: wake; onTriggered: root.sync() }
    // Titles, artists and lengths arrive one after another.
    Timer { id: settle; interval: 600; onTriggered: root.fetch() }
    Timer { interval: 60000; repeat: true; running: root.state === "offline" && root.key !== ""; onTriggered: root.fetch() }

    Process {
        id: fetcher
        stdout: StdioCollector { id: out }
        onExited: code => {
            if (root.loadedKey !== root.key || !root.key) { root.loadedKey = ""; settle.restart(); return; }
            if (code !== 0 && command[0] === "curl") root.failed = true;
            root.next(out.text);
        }
    }
    Process {
        id: romanizer
        stdout: StdioCollector { id: readings }
        onExited: {
            if (root.asked !== root.song) { root.romanize(); return; }
            const chunk = root.chunks[0], found = Romanize.answer(chunk, readings.text);
            root.chunks = root.chunks.slice(1);
            if (found) root.roman = Object.assign({}, root.roman, found);
            if (root.chunks.length) { root.askNext(); return; }
            // Meanwhile the lyrics may have been replaced by the ones with word times.
            const left = found && root.latin ? Romanize.missing(root.source, root.roman) : [];
            if (left.length && left.every(c => c.items.every(i => !chunk.items.includes(i)))) root.chunks = left;
            root.askNext();
            if (found && root.stored !== null && root.loadedKey) root.store(root.stored);
        }
    }
    FileView {
        id: shiftFile
        path: `${Paths.state}/lyrics-shift.json`
        printErrors: false
        onLoaded: try { root.shifts = JSON.parse(text()); } catch (e) { console.warn("lyrics-shift.json is unreadable, starting over"); }
    }
}
