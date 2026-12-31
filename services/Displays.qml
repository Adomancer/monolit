pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.theme
import "../logic/displays.mjs" as Logic

// Monitors: what they can do and how they are set. A change goes back by itself after 15 seconds
// unless someone keeps it, so a black screen repairs itself. Only what was kept is stored and sent again.
Singleton {
    id: root
    property bool started: false
    property var monitors: []          // [{ name, about, modes, now }]
    property var saved: ({})           // name: settings, from monitors.json
    property bool usable: true         // monitors.json can be read, so it may be written
    property var pending: null         // { name, before, want } while nobody has answered
    property int left: 0               // seconds until it goes back
    readonly property int patience: 15

    function start(): void { started = true; read(); settle.restart(); }
    function read(): void { if (list.running) list.again = true; else list.running = true; }
    function find(name: string): var { return monitors.find(m => m.name === name) ?? null; }
    function send(name: string, settings: var): bool {
        const lua = Logic.lua(name, settings);
        if (!lua || !Hyprland.usingLua) return false;
        Quickshell.execDetached(["hyprctl", "eval", lua]);
        after.restart();
        return true;
    }
    function apply(name: string, want: var): bool {
        const monitor = find(name);
        if (!monitor || pending || !send(name, want)) return false;
        pending = { name, before: monitor.now, want };
        left = patience;
        return true;
    }
    function keep(): bool {
        if (!pending) return false;
        const { name, want } = pending;
        pending = null;
        return store(Object.assign({}, saved, { [name]: want }));
    }
    function revert(): void {
        if (!pending) return;
        const { name, before } = pending;
        pending = null;
        send(name, before);
    }
    // Back to what the user's own Hyprland config says.
    function forget(name: string): bool {
        if (!saved[name] || pending) return false;
        const next = Object.assign({}, saved);
        delete next[name];
        if (!store(next)) return false;
        Quickshell.execDetached(["hyprctl", "reload"]);
        return true;
    }
    function store(next: var): bool {
        if (!usable) return false;
        saved = next;
        file.setText(Logic.serialize(next));
        return true;
    }

    Timer { interval: 1000; repeat: true; running: !!root.pending; onTriggered: if (--root.left <= 0) root.revert() }
    Timer { id: settle; interval: Motion.settle; onTriggered: Object.keys(root.saved).filter(n => root.pending?.name !== n).forEach(n => root.send(n, root.saved[n])) }
    Timer { id: after; interval: Motion.hold; onTriggered: root.read() }
    Process {
        id: list
        property bool again: false
        command: ["hyprctl", "monitors", "all", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.monitors = Logic.read(JSON.parse(text).filter(m => !m.disabled)); } catch (e) { console.warn("monitors could not be read:", e); }
            }
        }
        onExited: if (again) { again = false; Qt.callLater(root.read); }
    }
    FileView {
        id: file
        path: `${Paths.config}/monitors.json`
        blockLoading: true
        printErrors: false
        onLoaded: {
            try { JSON.parse(text() || "{}"); } catch (e) { root.usable = false; console.warn("monitors.json is broken, it is left alone"); return; }
            root.saved = Logic.parse(text());
        }
        onSaveFailed: console.warn("monitors.json could not be saved")
    }
    Connections {
        target: Hyprland
        enabled: root.started
        function onRawEvent(event: HyprlandEvent): void {
            // Reading its config again makes Hyprland forget what was sent.
            if (event.name === "configreloaded") { settle.restart(); after.restart(); }
            else if (event.name === "monitoradded" || event.name === "monitorremoved") after.restart();
        }
    }
}
