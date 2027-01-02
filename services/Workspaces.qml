pragma Singleton
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "../logic/workspaces.mjs" as Logic

// The only place that talks to Hyprland about workspaces and windows.
Singleton {
    id: root
    // Hyprland only reports the active window when it changes, so right after a start Wayland is asked.
    readonly property var window: Hyprland.activeToplevel ?? Hyprland.toplevels.values.find(t => t.wayland && t.wayland === ToplevelManager.activeToplevel) ?? null
    readonly property string app: window?.workspace && window.workspace === Hyprland.focusedWorkspace ? window.wayland?.appId ?? "" : ""     // in front now
    readonly property string title: {
        const id = app;
        if (id === "org.quickshell") return "";     // the settings window says itself what it is
        if (!window || !window.workspace || window.workspace !== Hyprland.focusedWorkspace) return "";
        return Logic.windowTitle(DesktopEntries.heuristicLookup(id)?.name ?? id, window.title);
    }
    function monitor(screen: ShellScreen): HyprlandMonitor { return Hyprland.monitorFor(screen); }
    function activeId(screen: ShellScreen): int { return monitor(screen)?.activeWorkspace?.id ?? 1; }
    function cells(screen: ShellScreen): var {
        const here = monitor(screen);
        const open = Hyprland.workspaces.values
            .filter(w => !w.monitor || w.monitor === here)
            .map(w => ({ id: w.id, windows: w.toplevels.values.length, urgent: w.urgent }));
        return Logic.cells(open, activeId(screen), Config.values["bar.hideEmpty"] ? 0 : Config.values["bar.workspaces"]);
    }
    function go(id: int): void {
        Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ workspace = "${id}" })` : `workspace ${id}`);
    }
    // Windows by their address, as Quickshell gives it.
    function focus(address: string): void { Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ window = "address:0x${address}" })` : `focuswindow address:0x${address}`); }
    function move(address: string, id: int): void { Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.window.move({ workspace = "${id}", follow = false, window = "address:0x${address}" })` : `movetoworkspacesilent ${id},address:0x${address}`); }
    function close(address: string): void { Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.window.close({ window = "address:0x${address}" })` : `closewindow address:0x${address}`); }
    function entryOf(window: var): var { return DesktopEntries.heuristicLookup(window?.wayland?.appId ?? ""); }
    function nameOf(window: var): string { return entryOf(window)?.name ?? window?.wayland?.appId ?? ""; }
    function scroll(screen: ShellScreen, delta: int): void {
        const from = activeId(screen), to = Logic.step(cells(screen), from, delta);
        if (to !== from) go(to);
    }
}
