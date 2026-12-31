pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.theme
import "../logic/windows.mjs" as Logic

// Window options, sent to Hyprland while it runs. Only what is set in config.json is sent,
// so lines in the user's own hyprland.lua win until someone touches the option here.
Singleton {
    id: root
    property bool started: false
    property var sent: []               // options Hyprland has from here, to put back after a reset
    property bool blurred: false
    property int rounded: 32            // what hypr/monolit.lua starts with
    readonly property var values: Config.values
    readonly property string accent: Accent.value
    function start(): void { started = true; settle.restart(); }
    onValuesChanged: settle.restart()
    onAccentChanged: settle.restart()
    Timer { id: settle; interval: Motion.settle; onTriggered: root.apply() }

    property string last
    function apply(): void {
        if (!started || !Hyprland.usingLua) return;
        const set = Logic.KEYS.filter(k => Config.changed(k)), blur = values["look.blur"];
        const lua = [Logic.options(values, Logic.KEYS.filter(k => set.includes(k) || sent.includes(k)))];
        if (set.includes("windows.border")) lua.push(Logic.border(accent, `${Colors.inkRaised}`));
        if (blur || blurred) lua.push(Logic.blur(blur));
        if (Metrics.radiusWindow !== rounded) lua.push(Logic.settingsWindow(Metrics.radiusWindow));
        sent = set;
        rounded = Metrics.radiusWindow;
        blurred = blur;
        const all = lua.filter(l => l).join(" ");
        if (!all || all === last) return;
        last = all;
        Quickshell.execDetached(["hyprctl", "eval", all]);
    }
    Connections {
        target: Hyprland
        // Reading its config again makes Hyprland forget all this.
        function onRawEvent(event: HyprlandEvent): void { if (event.name === "configreloaded") { root.last = ""; root.rounded = 32; settle.restart(); } }
    }
}
