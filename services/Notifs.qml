pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import "../logic/history.mjs" as Logic

// The notification server. `popups` are on screen; `history` is everything not dismissed yet, also from before a restart.
// Those are plain objects with the same fields and `stored` set; the program that sent them no longer listens.
Singleton {
    id: root
    readonly property bool silent: Config.values["notifications.dnd"]
    readonly property var live: server.trackedNotifications.values.slice().reverse()
    readonly property var history: [...live, ...stored].slice(0, keep)
    property var stored: []
    property var popups: []
    property var times: ({})
    readonly property int keep: Logic.KEEP
    readonly property bool remembers: Config.values["notifications.remember"]
    onHistoryChanged: later.restart()
    onRemembersChanged: later.restart()

    function chime(): void { Quickshell.execDetached(["pw-play", Paths.expand(Config.values["notifications.soundFile"])]); }
    function receivedAt(n: var): double { return n.stored ? n.time : times[n.id] ?? Date.now(); }
    function hide(n: Notification): void {
        popups = popups.filter(p => p !== n);
        if (n?.transient) n.dismiss();
    }
    function dismiss(n: var): void {
        if (n?.stored) stored = stored.filter(s => s !== n);
        else n?.dismiss();
    }
    function activate(n: var): void {
        const main = n.actions.find(a => a.identifier === "default");
        if (main) main.invoke();
        else dismiss(n);
    }
    function withdraw(id: int): void { server.trackedNotifications.values.find(n => n.id === id)?.dismiss(); }
    function clear(): void { stored = []; for (const n of server.trackedNotifications.values.slice()) n.dismiss(); }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true;
            // After a reload of the shell the same ones arrive again.
            const known = n.lastGeneration ? root.stored.find(s => Logic.same(s, n)) : null;
            root.times[n.id] = known?.time ?? Date.now();
            if (known) root.dismiss(known);
            n.closed.connect(() => { root.popups = root.popups.filter(p => p !== n); delete root.times[n.id]; });
            const all = trackedNotifications.values;
            if (all.length > root.keep) all[0].expire();
            if (n.lastGeneration || (root.silent && n.urgency !== NotificationUrgency.Critical)) return;
            if (Config.values["notifications.sound"]) root.chime();
            root.popups = [n, ...root.popups.filter(p => p !== n)].slice(0, Config.values["notifications.max"]);
        }
    }

    // Kept on disk for a week. They can be private, so only the user may read the file: it is made that way
    // before anything is written, and a new version keeps the rights of the old one.
    property bool usable: false
    Timer { id: later; interval: 300; onTriggered: root.save() }
    function save(): void {
        if (!usable) return;
        // Some only make sense right now, such as a warning about the battery.
        const now = live.filter(n => !n.transient && !n.hints["x-monolit-passing"]).map(n => Logic.entry(n, receivedAt(n)));
        const text = Logic.serialize(remembers ? [...now, ...stored] : []);
        if (text !== file.text()) file.setText(text);
    }
    Process {
        running: true
        command: ["sh", "-c", 'umask 077; mkdir -p -- "$(dirname -- "$1")" && touch -- "$1" && chmod 600 -- "$1"', "sh", `${Paths.state}/notifications.json`]
        onExited: code => { if (code === 0) file.path = `${Paths.state}/notifications.json`; else console.warn("notifications.json cannot be written"); }
    }
    FileView {
        id: file
        atomicWrites: true
        printErrors: false
        onLoaded: {
            if (root.usable) return;
            const read = Logic.parse(text(), Date.now());
            if (!read) { console.warn("notifications.json is broken, it is left alone"); return; }
            for (const n of root.live) { const known = read.find(s => Logic.same(s, n)); if (known && n.lastGeneration) { root.times[n.id] = known.time; read.splice(read.indexOf(known), 1); } }
            root.stored = read;
            root.usable = true;
            later.restart();
        }
        onSaveFailed: console.warn("notifications.json could not be saved")
    }
}
