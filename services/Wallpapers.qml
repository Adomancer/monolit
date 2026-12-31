pragma Singleton
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import "../logic/ground.mjs" as Ground

// `shown` is what the desktop and the accent use: a preview while choosing, otherwise the saved one.
Singleton {
    id: root
    readonly property string folder: Paths.expand(Config.values["wallpapers"])
    readonly property string saved: Paths.expand(Config.values["wallpaper"])
    property string preview: ""
    readonly property string shown: preview || saved
    readonly property alias count: files.count
    readonly property bool ready: files.status === FolderListModel.Ready

    function at(i: int): string { return files.get(i, "filePath") ?? ""; }
    function indexOf(path: string): int {
        for (let i = 0; i < files.count; i++) if (at(i) === path) return i;
        return -1;
    }
    function save(path: string): void { if (path) Config.set("wallpaper", path); preview = ""; }
    function random(): bool {
        if (!files.count) return false;
        const now = indexOf(saved);
        let i = Math.floor(Math.random() * files.count);
        if (i === now) i = (i + 1) % files.count;
        save(at(i));
        return true;
    }
    // Size in pixels, needed to find what lies behind a widget.
    property var size: null
    onShownChanged: measure.look()
    Component.onCompleted: measure.look()
    Process {
        id: measure
        property string path
        function look(): void { if (running || path === root.shown) return; path = root.shown; root.size = null; if (path) { command = ["file", "-bL", "--", path]; running = true; } }
        stdout: StdioCollector { onStreamFinished: root.size = Ground.pictureSize(text) }
        onExited: look()
    }
    FolderListModel {
        id: files
        folder: Paths.url(root.folder)
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
        caseSensitive: false
        showDirs: false
        sortField: FolderListModel.Name
    }
}
