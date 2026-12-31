// How the settings window groups and shows the config. Pure JS, tested in tests/settings.test.mjs.
// kind: toggle, choice, number or text. A number may carry a unit, which is an i18n key.
const toggle = key => ({ key, kind: "toggle" });
const number = (key, step, unit) => ({ key, kind: "number", step, unit });
const text = key => ({ key, kind: "text" });
const choice = (key, of) => ({ key, kind: "choice", of });
export const GROUPS = [
    { id: "look", icon: "image", items: [choice("style", ["carved", "slabs", "stones"]), choice("language", ["en", "id"]), text("accent"), text("wallpapers"), toggle("reduceMotion"), toggle("apps.colors")] },
    { id: "bar", icon: "layout", items: [toggle("bar.visible"), number("bar.workspaces", 1), toggle("bar.showTitle"), number("bar.lowBattery", 5, "percent"), text("clock.format")] },
    { id: "notifications", icon: "bell", items: [toggle("notifications.dnd"), number("notifications.timeout", 1000, "ms"), number("notifications.max", 1), toggle("osd.enabled"), number("osd.timeout", 250, "ms")] },
    { id: "sound", icon: "speakerHigh", items: [number("audio.step", 1, "percent"), number("audio.max", 10, "percent"), toggle("lyrics.online"), text("lyrics.folder")] },
    { id: "idle", icon: "lock", items: [number("idle.lock", 60, "seconds"), number("idle.screenOff", 60, "seconds"), number("idle.sleep", 300, "seconds")] },
    { id: "other", icon: "gear", items: [text("weather.place"), number("night.temperature", 250, "kelvin"), text("terminal"), text("capture.folder"), text("capture.videos"), text("capture.languages")] },
];
// Set elsewhere: the wallpaper through its own picker.
export const HIDDEN = ["wallpaper"];

// The next value of a number, kept inside its range and on the step grid.
export function stepped(value, delta, step, min, max) {
    const next = delta > 0 ? Math.floor(value / step) * step + step : Math.ceil(value / step) * step - step;
    return Math.max(min, Math.min(max, next));
}
