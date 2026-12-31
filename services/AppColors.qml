pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import "../logic/appcolors.mjs" as Logic

// Writes colour files for kitty and GTK into Monolit's own folder. Other programs only see them if their config includes them.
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
    Timer { id: settle; interval: 400; onTriggered: if (root.on) root.write() }

    function write(): void {
        const files = Logic.files({ ink: `${Colors.ink}`, inkRaised: `${Colors.inkRaised}`, paper: `${Colors.paper}`, muted: `${Colors.muted}`, accent });
        kitty.setText(files["kitty.conf"]);
        gtk.setText(files["gtk.css"]);
        json.setText(files["colors.json"]);
        // Running kitty windows reload their config on this signal.
        if (Quickshell.env("MONOLIT_TEST") !== "1") Quickshell.execDetached(["pkill", "-USR1", "-x", "kitty"]);
    }
    FileView { id: kitty; path: `${root.dir}/kitty.conf`; preload: false; printErrors: false }
    FileView { id: gtk; path: `${root.dir}/gtk.css`; preload: false; printErrors: false }
    FileView { id: json; path: `${root.dir}/colors.json`; preload: false; printErrors: false }
}
