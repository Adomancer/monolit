pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../logic/config.mjs" as Schema

// ~/.config/monolit/config.json, applied as soon as it changes.
// A broken file is never overwritten: the last good values stay in use and `problem` says why.
Singleton {
    id: root
    readonly property string dir: Quickshell.env("MONOLIT_CONFIG_DIR") || `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/monolit`
    property var values: Schema.defaults()
    property var raw: ({})
    property bool usable: true
    property string problem: ""

    function set(key: string, value: var): bool {
        if (!usable || !Schema.isValid(key, value)) return false;
        raw = Schema.withValue(raw, key, value);
        values = Object.assign({}, values, { [key]: value });
        file.setText(Schema.serialize(raw));
        return true;
    }
    function apply(text: string): void {
        const result = Schema.parse(text);
        usable = result.ok;
        problem = result.problems.join("; ");
        if (problem) console.warn("config.json:", problem);
        if (!result.ok) return;
        raw = result.raw;
        values = result.values;
    }

    FileView {
        id: file
        path: `${root.dir}/config.json`
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.apply(text())
        onSaveFailed: console.warn("config.json could not be saved")
    }
}
