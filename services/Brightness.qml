pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property string device
    property int max: 0
    property int current: 0
    property int wanted: -1
    readonly property bool available: max > 0
    readonly property int percent: available ? Math.round(current / max * 100) : 0
    signal touched

    function setPercent(p: int): void {
        if (!available) return;
        wanted = Math.max(1, Math.min(100, p));
        if (!writer.running) write();
    }
    function nudge(steps: int): void { setPercent((wanted >= 0 ? wanted : percent) + steps * 5); }
    function write(): void {
        writer.command = ["brightnessctl", "-m", "-d", device, "set", `${wanted}%`];
        writer.target = wanted;
        writer.running = true;
    }
    function read(line: string): void {
        const f = line.trim().split(",");
        if (f.length < 5) return;
        device = f[0]; current = parseInt(f[2]); max = parseInt(f[4]);
    }

    Process {
        running: true
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector { onStreamFinished: root.read(text.split("\n")[0]) }
    }
    Process {
        id: writer
        property int target
        stdout: StdioCollector { onStreamFinished: { root.read(text); root.touched(); } }
        // Keys repeat faster than the process runs, so only the latest target is written.
        onExited: if (root.wanted !== target) root.write(); else root.wanted = -1
    }
    // Changes made by other programs.
    FileView {
        path: root.device ? `/sys/class/backlight/${root.device}/brightness` : ""
        watchChanges: true
        onFileChanged: reload()
        onLoaded: { const v = parseInt(text()); if (!isNaN(v)) root.current = v; }
    }
}
