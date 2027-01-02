pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// The notification server. `popups` are on screen; `history` is everything not dismissed yet.
Singleton {
    id: root
    readonly property bool silent: Config.values["notifications.dnd"]
    readonly property var history: server.trackedNotifications.values.slice().reverse()
    property var popups: []
    property var times: ({})
    readonly property int keep: 50

    function chime(): void { Quickshell.execDetached(["pw-play", Paths.expand(Config.values["notifications.soundFile"])]); }
    function receivedAt(n: Notification): double { return times[n.id] ?? Date.now(); }
    function hide(n: Notification): void {
        popups = popups.filter(p => p !== n);
        if (n?.transient) n.dismiss();
    }
    function activate(n: Notification): void {
        const main = n.actions.find(a => a.identifier === "default");
        if (main) main.invoke();
        else n.dismiss();
    }
    function withdraw(id: int): void { server.trackedNotifications.values.find(n => n.id === id)?.dismiss(); }
    function clear(): void { for (const n of server.trackedNotifications.values.slice()) n.dismiss(); }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        imageSupported: true
        onNotification: n => {
            n.tracked = true;
            root.times[n.id] = Date.now();
            n.closed.connect(() => { root.popups = root.popups.filter(p => p !== n); delete root.times[n.id]; });
            const all = trackedNotifications.values;
            if (all.length > root.keep) all[0].expire();
            if (n.lastGeneration || (root.silent && n.urgency !== NotificationUrgency.Critical)) return;
            if (Config.values["notifications.sound"]) root.chime();
            root.popups = [n, ...root.popups.filter(p => p !== n)].slice(0, Config.values["notifications.max"]);
        }
    }
}
