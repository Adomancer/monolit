pragma Singleton
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell

// `shown` is what the desktop and the accent use: a preview while choosing, otherwise the saved one.
Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string folder: Config.values["wallpapers"].replace(/^~(?=\/|$)/, home)
    readonly property string saved: Config.values["wallpaper"].replace(/^~(?=\/|$)/, home)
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
    FolderListModel {
        id: files
        folder: `file://${encodeURI(root.folder)}`
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
        caseSensitive: false
        showDirs: false
        sortField: FolderListModel.Name
    }
}
