pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Whether there is a newer release, and going to it with one click. tools/update.sh does the work; nothing is installed unasked.
Singleton {
    id: root
    // unread, looking, current, available, installing, offline, failed; package, working and changed are not updated from here.
    property string state: "unread"
    property string version
    property string newest
    property double read: 0
    readonly property bool available: state === "available" || (newest !== "" && newest !== version && ["installing", "failed"].includes(state))
    readonly property bool mine: !["package", "working", "changed"].includes(state)
    readonly property bool busy: state === "looking" || state === "installing"
    readonly property string script: Quickshell.shellPath("tools/update.sh")

    function look(now: bool): void {
        if (busy || (!now && Date.now() - read < 6 * 3600 * 1000)) return;
        state = "looking";
        looker.running = true;
    }
    function install(): void {
        if (!available || busy) return;
        state = "installing";
        // It outlives this shell, which the update ends.
        Quickshell.execDetached([script, "button", I18n.t("updates.done", newest), I18n.t("updates.doneHint")]);
    }
    function failed(code: int): void { state = code === 3 ? "offline" : "failed"; }
    function news(): void { Quickshell.execDetached(["xdg-open", `https://github.com/Adomancer/monolit/releases/tag/${newest || version}`]); }

    Process {
        id: looker
        command: [root.script, "look"]
        stdout: StdioCollector { id: answer }
        onExited: code => Qt.callLater(() => {
            const [kind, version, newest] = answer.text.trim().split(" ");
            if (code !== 0 || !version) { root.state = "offline"; return; }
            root.version = version;
            root.newest = newest ?? "";
            root.read = Date.now();
            root.state = kind !== "release" ? kind : root.newest && root.newest !== version ? "available" : "current";
        })
    }
}
