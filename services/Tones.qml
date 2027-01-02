pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../logic/spectrum.mjs" as Logic

// The colour of every wallpaper. Each picture is looked at once, in the background, and remembered until it changes.
Singleton {
    id: root
    property var tones: ({})            // path: { at, tone }
    property var order: []
    property var waiting: []
    property bool started: false
    readonly property bool ready: Wallpapers.ready && file.loaded
    onReadyChanged: if (ready) sort()
    function start(): void { started = true; }
    Connections { target: Wallpapers; function onCountChanged(): void { renew.restart(); } }
    Timer { id: renew; interval: 300; onTriggered: if (root.ready) { root.sort(); root.look(); } }
    // Not while everything else is starting.
    Timer { interval: 5000; running: root.started && root.ready; onTriggered: root.look() }

    function sort(): void {
        const paths = Array.from({ length: Wallpapers.count }, (_, i) => Wallpapers.at(i));
        order = Logic.order(paths, tones);
    }
    function look(): void {
        if (quantizer.path) return;
        const list = [];
        for (let i = 0; i < Wallpapers.count; i++) if (tones[Wallpapers.at(i)]?.at !== Wallpapers.changed(i)) list.push({ path: Wallpapers.at(i), at: Wallpapers.changed(i) });
        waiting = list;
        next();
    }
    function next(): void {
        const one = waiting.shift();
        quantizer.path = one?.path ?? "";
        quantizer.at = one?.at ?? 0;
        if (one) { late.restart(); return; }
        late.stop();
        if (!quantizer.seen) return;
        quantizer.seen = 0;
        // Pictures that are gone are forgotten.
        const kept = {};
        for (let i = 0; i < Wallpapers.count; i++) if (tones[Wallpapers.at(i)]) kept[Wallpapers.at(i)] = tones[Wallpapers.at(i)];
        tones = kept;
        sort();
        file.setText(JSON.stringify(tones));
    }
    function keep(tone: var): void {
        if (!quantizer.path) return;
        tones[quantizer.path] = { at: quantizer.at, tone };
        // New places now and then, not with every picture.
        if (++quantizer.seen % 40 === 0) { tones = Object.assign({}, tones); sort(); }
        quantizer.path = "";
        Qt.callLater(next);
    }
    ColorQuantizer {
        id: quantizer
        property string path
        property real at
        property int seen: 0
        source: path ? Paths.url(path) : ""
        depth: 3
        rescaleSize: 48
        onColorsChanged: if (colors.length && path) root.keep(Logic.tone(Array.from(colors, c => c.toString())))
    }
    // A broken picture, or one with the very colours of the last, says nothing.
    Timer { id: late; interval: 2000; onTriggered: root.keep(quantizer.colors.length ? Logic.tone(Array.from(quantizer.colors, c => c.toString())) : null) }
    FileView {
        id: file
        property bool loaded: false
        path: `${Paths.cache}/tones.json`
        blockLoading: true
        atomicWrites: true
        printErrors: false
        onLoaded: { root.tones = Logic.parse(text()); loaded = true; }
        onLoadFailed: loaded = true
    }
}
