pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../logic/layout.mjs" as Logic

// ~/.config/monolit/layout.json: which widgets sit where, for the desktop and the lock screen.
Singleton {
    id: root
    property var layout: Logic.defaults()
    property bool usable: true

    function save(next: var): bool {
        if (!usable) return false;
        layout = next;
        file.setText(Logic.serialize(next));
        return true;
    }
    FileView {
        id: file
        path: `${Paths.config}/layout.json`
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const result = Logic.parse(text());
            root.usable = result.ok;
            if (!result.ok) { console.warn("layout.json is broken, it is left alone"); return; }
            if (result.dropped) console.warn("layout.json: skipped", result.dropped, "widgets");
            root.layout = result.layout;
        }
    }
}
