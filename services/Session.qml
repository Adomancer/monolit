pragma Singleton
import Quickshell
import Quickshell.Hyprland

Singleton {
    // MONOLIT_DRY_RUN=1 only logs, so tests can press every button.
    readonly property bool dry: Quickshell.env("MONOLIT_DRY_RUN") === "1"
    function run(what: string): void {
        if (dry) { console.info("session:", what); return; }
        if (what === "lock") Quickshell.execDetached(["loginctl", "lock-session"]);
        else if (what === "sleep") Quickshell.execDetached(["systemctl", "suspend"]);
        else if (what === "restart") Quickshell.execDetached(["systemctl", "reboot"]);
        else if (what === "shutdown") Quickshell.execDetached(["systemctl", "poweroff"]);
        else if (what === "logout") Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.exit()" : "exit");
    }
}
