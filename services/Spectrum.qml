pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Loudness per band from cava, only while music plays and something shows it.
Singleton {
    id: root
    property int users: 0
    readonly property int bands: 24
    readonly property var quiet: Array(bands).fill(0)
    property var levels: quiet
    readonly property bool active: users > 0 && Media.playing
    onActiveChanged: if (!active) levels = quiet

    Process {
        running: root.active
        command: ["setpriv", "--pdeathsig", "TERM", "cava", "-p", "/dev/stdin"]
        stdinEnabled: true
        onStarted: {
            write(`[general]\nbars=${root.bands}\nframerate=30\nsleep_timer=2\n[output]\nchannels=mono\nmethod=raw\nraw_target=/dev/stdout\ndata_format=ascii\nascii_max_range=100\n`);
            stdinEnabled = false;
        }
        onExited: stdinEnabled = true
        stdout: SplitParser { onRead: line => { if (root.active) root.levels = line.split(";", root.bands).map(v => Number(v) / 100); } }
    }
}
