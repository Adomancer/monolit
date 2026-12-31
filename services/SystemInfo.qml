pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Processor and memory use, read only while something shows it.
Singleton {
    id: root
    property int users: 0
    property real cpu: 0
    property real memory: 0
    property var last: null

    Timer { interval: 3000; repeat: true; running: root.users > 0; triggeredOnStart: true; onTriggered: { stat.reload(); mem.reload(); } }
    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const f = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = f.reduce((a, b) => a + b, 0), idle = f[3] + f[4];
            if (root.last && total > root.last.total) root.cpu = 1 - (idle - root.last.idle) / (total - root.last.total);
            root.last = { total, idle };
        }
    }
    FileView {
        id: mem
        path: "/proc/meminfo"
        onLoaded: {
            const kb = name => Number(text().match(new RegExp(`^${name}:\\s+(\\d+)`, "m"))?.[1] ?? 0);
            if (kb("MemTotal")) root.memory = 1 - kb("MemAvailable") / kb("MemTotal");
        }
    }
}
