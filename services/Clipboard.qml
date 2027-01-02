pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../logic/clips.mjs" as Clips

// History kept by cliphist. Content stays in cliphist; only previews are read here.
Singleton {
    id: root
    property var clips: []
    readonly property string cache: `${Quickshell.env("XDG_RUNTIME_DIR")}/monolit-clips`

    property bool watching: false
    function watch(): void { watching = true; }
    function refresh(): void { lister.running = true; }
    function copy(clip: var): void { Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "sh", clip.id]); }
    function copyText(text: string): void { Quickshell.execDetached(["wl-copy", "--", text]); }
    function remove(clip: var): void {
        clips = clips.filter(c => c.id !== clip.id);
        // Through stdin, so the text never shows up in a process list.
        eraser.queue.push(clip.line);
        eraser.next();
    }
    function wipe(): void { clips = []; Quickshell.execDetached(["sh", "-c", 'cliphist wipe; rm -rf -- "$1"', "sh", cache]); }

    Process {
        id: lister
        command: ["cliphist", "list"]
        stdout: StdioCollector { onStreamFinished: root.clips = Clips.parse(text) }
    }
    Process {
        id: eraser
        property var queue: []
        command: ["cliphist", "delete"]
        stdinEnabled: true
        function next(): void { if (!running && queue.length) { stdinEnabled = true; running = true; } }
        onStarted: { write(queue.shift() + "\n"); stdinEnabled = false; }
        onExited: next()
    }
    Process { running: root.watching; command: ["setpriv", "--pdeathsig", "TERM", "wl-paste", "--type", "text", "--watch", "cliphist", "store"] }
    Process { running: root.watching; command: ["setpriv", "--pdeathsig", "TERM", "wl-paste", "--type", "image", "--watch", "cliphist", "store"] }
}
