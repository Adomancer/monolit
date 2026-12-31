pragma Singleton
import Quickshell
import Quickshell.Hyprland

// Which panel is open. One at a time, on the monitor where it was asked for.
Singleton {
    readonly property list<string> names: ["launcher", "clipboard", "system", "network", "audio", "today", "music", "power", "wallpaper"]
    property string active: ""
    property string monitor: ""

    function open(name: string): bool {
        if (!names.includes(name)) return false;
        monitor = Hyprland.focusedMonitor?.name ?? "";
        active = name;
        return true;
    }
    function close(): void { active = ""; }
    function toggle(name: string): bool {
        if (active !== name) return open(name);
        close();
        return true;
    }
}
