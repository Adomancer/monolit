import Quickshell
import Quickshell.Io

// Everything the `monolit` command can ask for.
Scope {
    IpcHandler {
        target: "volume"
        function up(): void { Audio.nudge(1); }
        function down(): void { Audio.nudge(-1); }
        function mute(): void { Audio.toggleMute(); }
        function mic(): void { Audio.toggleMic(); }
        function get(): int { return Audio.percent; }
    }
    IpcHandler {
        target: "brightness"
        function up(): void { Brightness.nudge(1); }
        function down(): void { Brightness.nudge(-1); }
        function get(): int { return Brightness.percent; }
    }
    IpcHandler {
        target: "panel"
        function toggle(name: string): bool { return Panels.toggle(name); }
        function close(): void { Panels.close(); }
        function active(): string { return Panels.active; }
    }
    IpcHandler {
        target: "media"
        function toggle(): void { Media.toggle(); }
        function next(): void { Media.next(); }
        function previous(): void { Media.previous(); }
    }
    IpcHandler {
        target: "notifications"
        function clear(): void { Notifs.clear(); }
        function count(): int { return Notifs.history.length; }
        function silent(): bool { return Config.set("notifications.dnd", !Notifs.silent); }
    }
    IpcHandler {
        target: "wallpaper"
        function set(path: string): void { Wallpapers.save(path); }
        function random(): bool { return Wallpapers.random(); }
        function get(): string { return Wallpapers.saved; }
    }
    IpcHandler {
        target: "editor"
        function open(place: string): bool { return Editor.open(place); }
        function cancel(): void { Editor.cancel(); }
    }
    IpcHandler {
        target: "lyrics"
        function earlier(): void { Lyrics.nudge(0.2); }
        function later(): void { Lyrics.nudge(-0.2); }
        function state(): string { return `${Lyrics.state} ${Lyrics.index} ${Lyrics.shift}`; }
    }
    IpcHandler {
        target: "settings"
        function toggle(): void { Settings.active = !Settings.active; }
    }
    IpcHandler {
        target: "capture"
        function picture(): bool { return Capture.choose("picture"); }
        function text(): bool { return Capture.choose("text"); }
        function record(): bool { return Capture.choose("record"); }
        function stop(): void { Capture.stop(); }
    }
    IpcHandler {
        target: "style"
        function next(): bool { return Styles.next(); }
        function set(name: string): bool { return Config.set("style", name); }
        function get(): string { return Config.values["style"]; }
    }
    IpcHandler {
        target: "bar"
        function toggle(): bool { return Config.set("bar.visible", !Config.values["bar.visible"]); }
    }
    IpcHandler {
        target: "osd"
        function caps(): void { Osd.readCapsLock(); }
    }
    IpcHandler {
        target: "geometry"
        enabled: Geometry.on
        function report(): string { return Geometry.report(); }
    }
    IpcHandler {
        target: "config"
        function get(key: string): string { return JSON.stringify(Config.values[key]) ?? ""; }
        function set(key: string, json: string): bool {
            try { return Config.set(key, JSON.parse(json)); } catch (e) { return Config.set(key, json); }
        }
        function problem(): string { return Config.problem; }
    }
}
