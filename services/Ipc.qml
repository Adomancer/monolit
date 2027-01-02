import Quickshell
import Quickshell.Io
import "../logic/usage.mjs" as Logic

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
        target: "night"
        function toggle(): bool { NightLight.toggle(); return NightLight.on; }
        function get(): bool { return NightLight.on; }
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
        function line(): string { return Lyrics.line?.text ?? ""; }
        function state(): string { return `${Lyrics.state} ${Lyrics.index} ${Lyrics.shift}`; }
    }
    IpcHandler {
        target: "settings"
        function toggle(): void { if (!Settings.active) Settings.group = 0; Settings.active = !Settings.active; }
    }
    // tools/update.sh says why an update from the settings window did not happen.
    IpcHandler {
        target: "updates"
        function failed(code: int): void { Updates.failed(code); }
        function state(): string { return Updates.state; }
        function look(): void { Updates.look(true); }
        function install(): void { Updates.install(); }
    }
    IpcHandler {
        target: "capture"
        function picture(): bool { return Capture.choose("picture"); }
        function edit(): bool { return Capture.choose("edit"); }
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
        target: "mode"
        function toggle(): bool { return Config.set("look.mode", Accent.light ? "dark" : "light"); }
        function set(name: string): bool { return Config.set("look.mode", name); }
        function get(): string { return Accent.light ? "light" : "dark"; }
        function write(): void { if (AppColors.on) AppColors.write(); }
    }
    IpcHandler {
        target: "bar"
        function toggle(): bool { return Config.set("bar.visible", !Config.values["bar.visible"]); }
    }
    IpcHandler {
        target: "osd"
        function caps(): void { Osd.readCapsLock(); }
    }
    // The lock tells when it begins and ends, so that time does not count.
    IpcHandler {
        target: "usage"
        function locked(on: bool): void { Usage.setLocked(on); }
        function save(): void { Usage.finish(); }
        // Everything that is still on its way is written; the process that may then be ended is the answer.
        function leave(): int { Capture.stop(); Notifs.save(); Usage.finish(); return Quickshell.processId; }
        function hurry(away: int, gap: int): void { if (Geometry.on) { Usage.away = away; Usage.gap = gap; } }   // so the tests need not wait minutes
        function total(): int { Usage.mark(); return Math.round(Logic.day(Usage.data, Usage.today()).total); }
    }
    IpcHandler {
        target: "displays"
        enabled: Geometry.on
        function scale(name: string, scale: real): bool { return Displays.apply(name, Object.assign({}, Displays.find(name)?.now, { scale, place: "auto" })); }
        function mode(name: string, w: int, h: int): bool { return Displays.apply(name, Object.assign({}, Displays.find(name)?.now, { w, h, place: "auto" })); }
        function change(name: string, json: string): bool { return Displays.apply(name, Object.assign({}, Displays.find(name)?.now, { place: "auto" }, JSON.parse(json))); }
        function keep(): bool { return Displays.keep(); }
        function revert(): void { Displays.revert(); }
        function forget(name: string): bool { return Displays.forget(name); }
        function left(): int { return Displays.pending ? Displays.left : 0; }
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
