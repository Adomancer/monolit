pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "../logic/usage.mjs" as Logic

// How long each app was in front. Only app names and durations, in a file on this computer.
// Nothing counts while the screen is locked, nobody is there, the machine sleeps or counting is off.
Singleton {
    id: root
    property var data: Logic.empty()
    property bool usable: true
    property bool dirty: false
    property bool locked: false
    property double since: 0             // when the stretch being counted began
    property string app                  // and what was in front then
    readonly property string front: Workspaces.app === "org.quickshell" ? "" : Workspaces.app      // the settings window is not an app
    readonly property bool counting: started && usable && Config.values["wellbeing.track"] && !locked && !idle.isIdle && front !== ""
    property bool started: false
    readonly property var words: ({ h: I18n.t("time.h"), m: I18n.t("time.m") })
    property int away: 120               // seconds without input until nobody is there
    property int gap: 60000     // longer than this between two looks means the machine slept

    function start(): void { started = true; look.running = true; }
    function span(seconds: real): string { return Logic.span(seconds, words); }
    function limitText(minutes: int): string { return minutes ? span(minutes * 60) : I18n.t("osd.off"); }
    function entry(id: string): DesktopEntry { return DesktopEntries.applications.values.length ? DesktopEntries.heuristicLookup(id) : null; }     // asks again once the list is there
    function nameOf(id: string): string { return entry(id)?.name || id; }
    function today(): string { return Logic.dayKey(new Date()); }

    onFrontChanged: mark()
    onCountingChanged: mark()
    Timer { interval: 20000; repeat: true; running: root.counting; onTriggered: root.mark() }

    // Closes the current stretch and begins the next one.
    function mark(): void {
        const now = Date.now();
        if (since && app && now > since && now - since <= gap) {
            data = Logic.add(data, app, since, now);
            dirty = true;
            remind(app);
        }
        app = front;
        since = counting ? now : 0;
    }
    function remind(id: string): void {
        const limit = Config.values["wellbeing.remind"] ? Logic.due(data, id, today()) : 0;
        if (!limit) return;
        data = Logic.markTold(data, id, today());
        Quickshell.execDetached(["notify-send", "-a", I18n.t("settings.wellbeing"), "-i", Quickshell.shellPath("assets/logo/icon.svg"), "--", nameOf(id), I18n.t("usage.reached", span(limit * 60))]);
    }
    function setLimit(id: string, minutes: int): void { data = Logic.withLimit(data, id, minutes); dirty = true; }
    function clear(): void { data = Object.assign({}, data, { days: {}, imported: {}, told: {} }); dirty = true; imported = -1; save(); }

    function save(): void {
        if (!dirty || !usable) return;
        dirty = false;
        file.setText(Logic.serialize(data));
    }
    Timer { interval: 60000; repeat: true; running: root.dirty; onTriggered: root.save() }
    // `monolit stop` and `restart` ask for this: being killed leaves no time for it.
    function finish(): void { mark(); save(); file.waitForJob(); }
    Component.onDestruction: finish()
    FileView {
        id: file
        path: `${Paths.state}/usage.json`
        blockLoading: true
        blockWrites: true
        atomicWrites: true
        printErrors: false
        onLoaded: {
            const read = Logic.parse(text());
            root.usable = !!read;
            if (read) root.data = read; else console.warn("usage.json is broken, it is left alone");
        }
        // Missing is a fresh start. Anything else, such as no permission, is left alone.
        onLoadFailed: error => { root.usable = error === FileViewError.FileNotFound; if (!root.usable) console.warn("usage.json is broken, it is left alone"); }
        onSaveFailed: { root.dirty = true; console.warn("usage.json could not be saved"); }
    }

    IdleMonitor { id: idle; enabled: root.started && !Awake.leaving && Config.values["wellbeing.track"]; timeout: root.away; respectInhibitors: true }

    // The lock tells when it begins and ends. Asking now and then covers a restart, or a lock that was killed.
    function setLocked(on: bool): void { locked = on; }
    Process { id: look; command: ["hyprctl", "locked"]; stdout: StdioCollector { onStreamFinished: root.locked = text.trim() === "true" } }
    Timer { interval: 60000; repeat: true; running: root.locked; onTriggered: look.running = true }

    // History of the shell used before. Its database is only read.
    readonly property string source: `${Quickshell.env("XDG_STATE_HOME") || Paths.home + "/.local/state"}/serpantinum/focustime/focustime.db`
    property bool available: false
    property int imported: -1            // days that came in; -2 when it failed
    readonly property bool importing: reader.running
    function lookForSource(): void { finder.running = true; }
    function importOld(): void { if (importing) return; imported = -1; reader.running = true; }
    Process { id: finder; command: ["test", "-r", root.source]; onExited: code => root.available = code === 0 }
    Process {
        id: reader
        command: ["python3", "-I", Quickshell.shellPath("tools/import-serpantinum.py"), root.source]
        stdout: StdioCollector { id: old }
        onExited: code => {
            let days = null;
            try { if (code === 0) days = JSON.parse(old.text); } catch (e) { console.warn("import:", e); }
            if (!days || !root.usable) { root.imported = -2; return; }
            root.data = Logic.withImport(root.data, days);
            root.imported = Object.keys(root.data.imported).length;
            root.dirty = true;
            root.save();
        }
    }
}
