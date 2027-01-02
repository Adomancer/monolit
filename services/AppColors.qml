pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import "../logic/appcolors.mjs" as Logic
import "../logic/palettes.mjs" as Palettes

// Writes colour files for kitty, Ski, GTK and Qt into Monolit's own folder. tools/apps.sh connects the programs to them.
Singleton {
    id: root
    readonly property string dir: `${Paths.config}/colors`
    readonly property bool on: started && Config.values["apps.colors"]
    property bool started: false
    // The accent service knows the final colour; Colors.accent is still moving there.
    readonly property string accent: Accent.value
    function start(): void { started = true; }
    onOnChanged: settle.restart()
    onAccentChanged: settle.restart()
    // The palette can change without the accent, and one palette is made from it.
    Connections { target: Colors; function onInkChanged(): void { settle.restart(); } }
    Timer { id: settle; interval: 400; onTriggered: if (root.on) root.write() }

    function colors(light: bool): var {
        const c = Palettes.look(Colors.palette, light, Accent.source);
        return { ink: c.ink, inkRaised: Metrics.pick(c.raised, c.high, c.raised), paper: c.paper, muted: c.muted, danger: c.danger, accent: c.accent, light };
    }
    function write(): void {
        const all = Logic.files(colors(Colors.light), colors(!Colors.light));
        for (const file of [kitty, gtk, gtk4, qt, desktop, json, ski]) file.setText(all[file.name]);
    }
    component Out: FileView { required property string name; path: `${root.dir}/${name}`; preload: false; printErrors: false }
    Out { id: kitty; name: "kitty.conf" }
    Out { id: gtk; name: "gtk.css" }
    Out { id: gtk4; name: "gtk4.css" }
    Out { id: qt; name: "qt.conf" }
    Out { id: desktop; name: "desktop" }
    Out { id: json; name: "colors.json" }
    // Written last, so everything is there when the running programs are told.
    Out { id: ski; name: "ski.json"; onSaved: Quickshell.execDetached([Quickshell.shellPath("tools/apps.sh"), "sync"]) }
}
