pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "../logic/capture.mjs" as Logic

// Screenshots, drawing on them, reading text from the screen, and recording.
Singleton {
    id: root
    property bool active: false          // the chooser is open
    property string action: "picture"    // picture, text or record
    property bool editing: false         // a picture goes straight to the editor
    property string monitor
    property bool block: false           // a dragged area is read as one block of text, a window or screen as scattered text
    property string frozen               // a still of the screen, shown while choosing
    readonly property bool recording: recorder.running
    property double since: 0
    readonly property string still: `${Quickshell.env("XDG_RUNTIME_DIR")}/monolit-still.png`

    function choose(what: string): bool {
        if (!["picture", "edit", "text", "record"].includes(what)) return false;
        if (what === "record" && recording) { stop(); return true; }
        if (active || freezer.running) return true;
        Panels.close();
        editing = what === "edit";
        action = editing ? "picture" : what;
        monitor = Hyprland.focusedMonitor?.name ?? "";
        wait.restart();
        return true;
    }
    function cancel(): void { active = false; frozen = ""; Quickshell.execDetached(["rm", "-f", still]); }
    function say(title: string, body: string, picture: string, more: var): void {
        Quickshell.execDetached(["notify-send", "-a", "Monolit", "-i", picture || Quickshell.shellPath("assets/logo/icon.svg"), ...(more ?? []), "--", title, body]);
    }
    // Opens Satty. What is drawn there goes into a second file, so the screenshot itself stays.
    function edit(path: string): void { opener.queue.push(path); opener.next(); }
    Process {
        id: opener
        property var queue: []
        property string path
        function next(): void {
            if (running || !queue.length) return;
            path = queue.shift();
            command = ["sh", "-c", 'command -v satty > /dev/null || exit 2; [ -r "$1" ] || exit 3', "sh", path];
            running = true;
        }
        onExited: code => {
            if (code === 0) Quickshell.execDetached(["satty", `--filename=${path}`, `--output-filename=${Logic.editedName(path)}`, "--copy-command=wl-copy"]);
            else root.say(I18n.t(code === 2 ? "capture.noEditor" : "capture.gone"), code === 2 ? I18n.t("capture.noEditorHint") : path.replace(Paths.home, "~"), "");
            Qt.callLater(next);
        }
    }
    // Called once the chosen part has been written to `path`.
    function finish(path: string): void {
        if (action === "text") reader.read(path);
        else { Quickshell.execDetached(["sh", "-c", 'wl-copy --type image/png < "$1"', "sh", path]); if (editing) edit(path); else say(I18n.t("capture.saved"), path.replace(Paths.home, "~"), path, ["-h", `string:x-monolit-edit:${path}`]); }
    }
    function target(): string {
        return action === "text" ? `${Quickshell.env("XDG_RUNTIME_DIR")}/monolit-text.png` : `${Paths.expand(Config.values["capture.folder"])}/${Logic.fileName(new Date(), "png")}`;
    }
    function record(area: var, name: string): void {
        const file = `${Paths.expand(Config.values["capture.videos"])}/${Logic.fileName(new Date(), "mp4")}`;
        recorder.file = file;
        recorder.command = ["sh", "-c", 'mkdir -p -- "$(dirname -- "$1")" && shift && exec gpu-screen-recorder "$@"', "sh", file,
            ...(area ? ["-w", "region", "-region", `${area.w}x${area.h}+${area.x}+${area.y}`] : ["-w", name]), "-f", "60", "-a", "default_output", "-o", file];
        since = Date.now();
        recorder.running = true;
    }
    function stop(): void { if (recording) recorder.signal(2); }

    // Gives a closing panel time to leave the picture.
    Timer { id: wait; interval: 200; onTriggered: freezer.running = true }
    Process {
        id: freezer
        command: ["sh", "-c", 'umask 077; exec grim -l 0 -o "$1" "$2"', "sh", root.monitor, root.still]
        onExited: code => {
            if (code !== 0) { root.say(I18n.t("capture.failed"), "grim", ""); return; }
            root.frozen = `file://${root.still}?${Date.now()}`;
            root.active = true;
        }
    }
    Process {
        id: reader
        property string path
        function read(p: string): void { path = p; command = ["tesseract", p, "-", "-l", Config.values["capture.languages"], "--psm", root.block ? "6" : "11"]; running = true; }
        stdout: StdioCollector { id: words }
        onExited: code => {
            const text = words.text.trim().replace(/\n\s*\n/g, "\n");
            Quickshell.execDetached(["rm", "-f", path]);
            if (code !== 0 || !text) { root.say(I18n.t(code ? "capture.failed" : "capture.noText"), code ? "tesseract" : "", ""); return; }
            Clipboard.copyText(text);
            root.say(I18n.t("capture.textCopied"), text.slice(0, 200), "");
        }
    }
    Process {
        id: recorder
        property string file
        onExited: code => root.say(I18n.t(code === 0 ? "capture.recorded" : "capture.failed"), code === 0 ? file.replace(Paths.home, "~") : "gpu-screen-recorder", "")
    }
}
