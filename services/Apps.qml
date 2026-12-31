pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Installed apps, how often each was started, and starting them.
Singleton {
    id: root
    property var uses: ({})
    readonly property string dir: Quickshell.env("MONOLIT_STATE_DIR") || `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/monolit`
    readonly property var list: DesktopEntries.applications.values.filter(e => !e.noDisplay)
        .map(e => ({ kind: "app", id: e.id, name: e.name, detail: e.genericName, picture: e.icon, extra: [e.genericName, ...e.keywords], entry: e }))

    function launch(entry: DesktopEntry): void {
        const command = Array.from(entry.command);
        Quickshell.execDetached({
            command: entry.runInTerminal ? [Config.values["terminal"], "-e", ...command] : command,
            workingDirectory: entry.workingDirectory || Quickshell.env("HOME")
        });
        count(entry.id);
    }
    function count(id: string): void {
        uses = Object.assign({}, uses, { [id]: (uses[id] ?? 0) + 1 });
        file.setText(JSON.stringify(uses));
    }
    FileView {
        id: file
        path: `${root.dir}/launches.json`
        printErrors: false
        onLoaded: try { root.uses = JSON.parse(text()); } catch (e) { console.warn("launches.json is unreadable, starting over"); }
    }
}
