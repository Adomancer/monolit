// How the settings window groups and shows the config. Pure JS, tested in tests/settings.test.mjs.
// kind: toggle, choice, number, text, or a control of its own: place, palette, accent, bar, clock, style.
// A number may carry a unit, which is an i18n key, and `late`: it applies when the pointer lets go.
import { match } from "./search.mjs";
import { SCHEMA } from "./config.mjs";

const toggle = key => ({ key, kind: "toggle" });
const number = (key, step, unit, more) => Object.assign({ key, kind: "number", step, unit, min: SCHEMA[key].min, max: SCHEMA[key].max }, more);
const text = key => ({ key, kind: "text" });
const choice = key => ({ key, kind: "choice", of: SCHEMA[key].of });
const own = (key, kind) => ({ key, kind });
const section = (id, ...items) => ({ id, items });
const hour = { max: 3600 };

// A group with `page` also shows surfaces/settings/pages/<Id>Page.qml below its options.
export const GROUPS = [
    { id: "look", icon: "palette", sections: [
        section("style", own("style", "style"), choice("look.mode"), own("look.palette", "palette"), own("accent", "accent")),
        section("shape", number("look.scale", 5, "percent", { late: true }), number("look.roundness", 10, "percent"), number("look.opacity", 5, "percent"), toggle("look.blur")),
        section("motion", number("look.speed", 10, "percent"), toggle("reduceMotion")),
        section("type", text("look.displayFont"), text("look.textFont")),
    ] },
    { id: "bar", icon: "layout", sections: [
        section("parts", own("bar.layout", "bar")),
        section("place", toggle("bar.visible"), choice("bar.position"), toggle("bar.autohide"), number("bar.size", 5, "percent", { late: true })),
        section("workspaces", choice("bar.marks"), number("bar.workspaces", 1), toggle("bar.hideEmpty")),
        section("clock", own("clock.format", "clock"), toggle("bar.date")),
        section("details", toggle("bar.logo"), toggle("bar.showTitle"), toggle("bar.bluetooth"), toggle("bar.batteryPercent"), number("bar.lowBattery", 5, "percent")),
    ] },
    { id: "desktop", icon: "image", sections: [
        section("wallpaper", text("wallpapers")),
        section("colours", toggle("apps.colors")),
    ] },
    { id: "displays", icon: "monitor", page: true, sections: [] },
    { id: "windows", icon: "appWindow", sections: [
        section("space", number("windows.gapsIn", 1, "pixels"), number("windows.gapsOut", 1, "pixels")),
        section("frame", number("windows.rounding", 1, "pixels"), number("windows.border", 1, "pixels"), number("windows.inactive", 5, "percent")),
    ] },
    { id: "launcher", icon: "search", sections: [
        section("results", number("launcher.rows", 1), toggle("launcher.learn"), choice("launcher.web")),
        section("apps", text("terminal")),
    ] },
    { id: "notifications", icon: "bell", sections: [
        section("popups", toggle("notifications.dnd"), own("notifications.position", "place"), number("notifications.timeout", 1000, "ms"), number("notifications.max", 1), toggle("notifications.remember"), toggle("notifications.sound"), text("notifications.soundFile"), toggle("battery.warn")),
        section("osd", toggle("osd.enabled"), own("osd.position", "place"), number("osd.timeout", 250, "ms"), toggle("osd.capsLock")),
    ] },
    { id: "sound", icon: "speakerHigh", sections: [
        section("volume", number("audio.step", 1, "percent"), number("audio.max", 10, "percent")),
        section("lyrics", toggle("lyrics.online"), toggle("lyrics.words"), toggle("lyrics.latin"), text("lyrics.folder")),
    ] },
    { id: "idle", icon: "lock", sections: [
        section("idle", number("idle.lock", 60, "seconds", hour), number("idle.screenOff", 60, "seconds", hour), number("idle.sleep", 300, "seconds", hour), toggle("idle.media")),
    ] },
    { id: "wellbeing", icon: "hourglass", page: true, sections: [
        section("tracking", toggle("wellbeing.track"), toggle("wellbeing.remind")),
    ] },
    { id: "capture", icon: "camera", sections: [
        section("folders", text("capture.folder"), text("capture.videos")),
        section("reading", text("capture.languages")),
    ] },
    { id: "other", icon: "gear", sections: [
        section("region", choice("language"), text("weather.place"), choice("weather.unit")),
        section("night", toggle("night.schedule"), number("night.from", 15, "clock"), number("night.to", 15, "clock"), number("night.temperature", 250, "kelvin")),
    ] },
    { id: "updates", icon: "download", page: true, sections: [] },
];
// Set elsewhere: the wallpaper through its own picker.
export const HIDDEN = ["wallpaper"];
export const CLOCKS = ["HH:mm", "HH:mm:ss", "h:mm AP"];

export const items = group => [].concat(...group.sections.map(s => s.items));

// The first page: every group is a stone. x, y, w and h count in twelfths of the page.
const stone = (id, x, y, w, h) => ({ id, x, y, w, h });
export const WALL = [
    stone("look", 0, 0, 7, 4), stone("desktop", 7, 0, 5, 6), stone("bar", 0, 4, 7, 2),
    stone("notifications", 0, 6, 3, 3), stone("sound", 3, 6, 4, 3), stone("idle", 7, 6, 3, 3), stone("wellbeing", 10, 6, 2, 3),
    stone("displays", 0, 9, 2, 3), stone("windows", 2, 9, 2, 3), stone("launcher", 4, 9, 2, 3), stone("capture", 6, 9, 2, 3), stone("other", 8, 9, 2, 3), stone("updates", 10, 9, 2, 3),
];
// The stone an arrow key goes to: the closest in that direction, and of those the one most in line.
export function neighbour(index, dx, dy) {
    const a = WALL[index], mid = s => [s.x + s.w / 2, s.y + s.h / 2];
    let best = index, least = Infinity;
    WALL.forEach((b, i) => {
        const ahead = dx > 0 ? b.x - a.x - a.w : dx < 0 ? a.x - b.x - b.w : dy > 0 ? b.y - a.y - a.h : a.y - b.y - b.h;
        if (i === index || ahead < 0) return;
        const off = dx ? Math.abs(mid(b)[1] - mid(a)[1]) : Math.abs(mid(b)[0] - mid(a)[0]);
        const apart = ahead * 100 + off;
        if (apart < least) { least = apart; best = i; }
    });
    return best;
}

// Roughly how high the card of an option is, next to that of a switch.
const WEIGHT = { toggle: 1, number: 1.4, choice: 1.5, clock: 1.5, text: 1.5, palette: 1.5, accent: 2.1, style: 2.4, place: 2.8 };
const weigh = items => items.reduce((sum, i) => sum + WEIGHT[i.kind], .6);
// Sections in two columns, each where there is more room. `taken` is what already stands in the left one.
// A section on its own is shared between both; then the second half has no title.
export function columns(sections, taken) {
    const wide = sections.filter(s => s.items.some(i => i.kind === "bar")), rest = sections.filter(s => !wide.includes(s));
    const left = [], right = [], high = [taken || 0, 0];
    if (rest.length === 1 && !taken && rest[0].items.length > 1) {
        const half = Math.ceil(rest[0].items.length / 2);
        return { wide, left: [Object.assign({}, rest[0], { items: rest[0].items.slice(0, half) })], right: [{ id: "", title: "", items: rest[0].items.slice(half) }] };
    }
    for (const s of rest) { const c = high[0] <= high[1] ? 0 : 1; (c ? right : left).push(s); high[c] += weigh(s.items); }
    return { wide, left, right };
}

// The options that fit a search, as groups with one section each. `name` turns an i18n key into text.
export function find(query, name) {
    return GROUPS.map(g => ({ id: g.id, items: items(g).filter(i => match(query, name(`set.${i.key}`)) >= 50 || match(query, name(`settings.${g.id}`)) >= 75) })).filter(g => g.items.length);
}
export const finds = (query, ...texts) => texts.some(t => match(query, t) >= 50);
// What a number says: [i18n key, value].
export function shown(item, value) {
    if (value === 0 && item.key.startsWith("idle.")) return ["osd.off"];
    if (item.unit === "clock") return ["unit.clock", [Math.floor(value / 60), value % 60].map(n => String(n).padStart(2, "0")).join(":")];
    return [`unit.${item.unit ?? "none"}`, item.unit === "ms" ? value / 1000 : item.unit === "seconds" ? value / 60 : value];
}
// The value at a place on the slider.
export function at(item, fraction) {
    const v = Math.round((item.min + fraction * (item.max - item.min)) / item.step) * item.step;
    return Math.max(item.min, Math.min(item.max, v));
}
// The next value of a number, kept inside its range and on the step grid.
export function stepped(value, delta, step, min, max) {
    const next = delta > 0 ? Math.floor(value / step) * step + step : Math.ceil(value / step) * step - step;
    return Math.max(min, Math.min(max, next));
}
