pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import "../logic/appcolors.mjs" as Logic

// Writes colour files for kitty, Ski and GTK into Monolit's own folder. tools/apps.sh connects kitty and Ski to them.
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

    function write(): void {
        const files = Logic.files({ ink: `${Colors.ink}`, inkRaised: `${Colors.inkRaised}`, paper: `${Colors.paper}`, muted: `${Colors.muted}`, accent });
        kitty.setText(files["kitty.conf"]);
        gtk.setText(files["gtk.css"]);
        json.setText(files["colors.json"]);
        ski.setText(files["ski.json"]);
    }
    FileView { id: kitty; path: `${root.dir}/kitty.conf`; preload: false; printErrors: false }
    // Written last, so everything is there when the running programs are told.
    FileView { id: ski; path: `${root.dir}/ski.json`; preload: false; printErrors: false; onSaved: Quickshell.execDetached([Quickshell.shellPath("tools/apps.sh"), "sync"]) }
    FileView { id: gtk; path: `${root.dir}/gtk.css`; preload: false; printErrors: false }
    FileView { id: json; path: `${root.dir}/colors.json`; preload: false; printErrors: false }
}
