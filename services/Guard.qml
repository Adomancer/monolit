pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "../logic/logind.mjs" as Logind

// Locks on request, before sleep and when idle. The lock itself is a separate process.
Singleton {
    id: root
    // Test sessions must not react to the real machine going to sleep.
    readonly property bool watching: started && Quickshell.env("MONOLIT_TEST") !== "1"
    // Watching for idleness only concerns this session, so a test may ask for it.
    readonly property bool idling: watching || started && Quickshell.env("MONOLIT_TEST_IDLE") === "1"
    property bool started: false
    readonly property string command: Quickshell.shellPath("bin/monolit")
    readonly property string session: Logind.sessionPath(Quickshell.env("XDG_SESSION_ID") || "")
    // Ends a helper together with the shell, also when the shell is killed. A forgotten one would hold back sleep for good.
    readonly property list<string> bound: ["setpriv", "--pdeathsig", "TERM"]
    function start(): void { started = true; }
    function lock(): void { Quickshell.execDetached([command, "lock"]); }

    Process {
        running: root.watching
        command: [...root.bound, "gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1"]
        stdout: SplitParser {
            onRead: line => {
                const what = Logind.read(line, root.session);
                if (what === "lock") root.lock();
                else if (what === "sleep") beforeSleep.running = true;
                else if (what === "wake") { delay.running = root.watching; root.screens(true); }
            }
        }
    }
    // Holds sleep back for a moment, until the screen is really locked.
    Process { id: delay; running: root.watching; command: [...root.bound, "systemd-inhibit", "--what=sleep", "--mode=delay", "--who=Monolit", "--why=Lock the screen first", "sleep", "infinity"] }
    Process { id: beforeSleep; command: [root.command, "lock", "--wait"]; onExited: delay.running = false }

    function screens(on: bool): void { Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.dpms({ action = "${on ? "on" : "off"}" })` : `dpms ${on ? "on" : "off"}`); }
    component Idle: IdleMonitor {
        property int after: 0
        enabled: root.idling && !Awake.leaving && after > 0 && !(Media.playing && Config.values["idle.media"])
        timeout: Math.max(1, after)
        respectInhibitors: true
    }
    Idle { after: Config.values["idle.lock"]; onIsIdleChanged: if (isIdle) root.lock() }
    Idle { after: Config.values["idle.screenOff"]; onIsIdleChanged: root.screens(!isIdle) }
    Idle { after: Config.values["idle.sleep"]; onIsIdleChanged: if (isIdle) Session.run("sleep") }
}
