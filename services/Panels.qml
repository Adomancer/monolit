pragma Singleton
import Quickshell
import Quickshell.Hyprland
import qs.theme

// Which panel is open. One at a time, on the monitor where it was asked for.
Singleton {
    readonly property list<string> names: ["launcher", "clipboard", "system", "network", "audio", "today", "music", "power", "wellbeing", "wallpaper", "tray", "keys", "overview"]
    property string active: ""
    property string monitor: ""
    property var trayItem: null      // whose menu the "tray" panel shows
    property var bars: []            // clicks on these windows do not close the panel
    // A bar that hides itself reserves no room, so a panel has to step aside while it shows.
    readonly property int step: Config.values["bar.visible"] && Config.values["bar.autohide"] ? Metrics.barZone : 0
    readonly property bool onRight: ["system", "network", "audio", "today", "music", "power", "wellbeing", "tray"].includes(active)

    readonly property bool onLeft: ["launcher", "clipboard", "keys"].includes(active)

    function open(name: string): bool {
        if (!names.includes(name)) return false;
        monitor = Hyprland.focusedMonitor?.name ?? "";
        active = name;
        return true;
    }
    function openTray(item: var): void {
        if (active === "tray" && trayItem === item) { close(); return; }
        trayItem = item;
        open("tray");
    }
    function close(): void { active = ""; }
    function toggle(name: string): bool {
        if (active !== name) return open(name);
        close();
        return true;
    }
}
