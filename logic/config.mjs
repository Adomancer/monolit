// Schema, validation and migration for config.json. Pure JS, tested in tests/config.test.mjs.
export const VERSION = 1;
const HEX = /^#[0-9a-f]{6}$/i;

export const SCHEMA = {
    "language": { value: "en", of: ["en", "id"] },
    "style": { value: "stones", of: ["carved", "slabs", "stones"] },
    "reduceMotion": { value: false },
    "accent": { value: "auto", check: v => v === "auto" || HEX.test(v) },
    "wallpaper": { value: "" },
    "wallpapers": { value: "~/Pictures/Wallpapers" },
    "terminal": { value: "kitty" },
    "bar.visible": { value: true },
    "bar.workspaces": { value: 5, min: 1, max: 10 },
    "bar.showTitle": { value: true },
    "bar.lowBattery": { value: 15, min: 5, max: 50 },
    "clock.format": { value: "HH:mm" },
    "osd.enabled": { value: true },
    "osd.timeout": { value: 1500, min: 500, max: 10000 },
    "notifications.dnd": { value: false },
    "notifications.timeout": { value: 6000, min: 1000, max: 60000 },
    "notifications.max": { value: 3, min: 1, max: 6 },
    "night.temperature": { value: 4000, min: 1500, max: 6000 },
    "weather.place": { value: "" },
    "apps.colors": { value: false },
    "capture.folder": { value: "~/Pictures/Screenshots" },
    "capture.videos": { value: "~/Videos/Recordings" },
    "capture.languages": { value: "eng", check: v => /^[A-Za-z_+]{3,60}$/.test(v) },
    "idle.lock": { value: 600, min: 0, max: 86400 },
    "idle.screenOff": { value: 660, min: 0, max: 86400 },
    "idle.sleep": { value: 0, min: 0, max: 86400 },
    "lyrics.online": { value: true },
    "lyrics.folder": { value: "" },
    "audio.step": { value: 5, min: 1, max: 20 },
    "audio.max": { value: 100, min: 100, max: 150 },
};

// MIGRATIONS[n] turns a version n object into version n + 1.
const MIGRATIONS = {};

export function defaults() {
    const values = {}; // QML's engine has no Object.fromEntries
    for (const key of Object.keys(SCHEMA)) values[key] = SCHEMA[key].value;
    return values;
}
export function isValid(key, v) {
    const s = SCHEMA[key];
    if (!s || typeof v !== typeof s.value) return false;
    if (typeof v === "number" && (!Number.isFinite(v) || v < s.min || v > s.max)) return false;
    return (!s.of || s.of.includes(v)) && (!s.check || s.check(v));
}
const isObject = v => v !== null && typeof v === "object" && !Array.isArray(v);

function read(raw, path) {
    return path.split(".").reduce((o, k) => isObject(o) ? o[k] : undefined, raw);
}

// Returns { ok, values, raw, problems }. ok is false only when the file cannot be used at all.
export function parse(text) {
    let raw;
    try { raw = text.trim() ? JSON.parse(text) : {}; } catch (e) { return { ok: false, problems: [String(e.message)] }; }
    if (!isObject(raw)) return { ok: false, problems: ["the top level must be an object"] };
    const from = raw.version ?? VERSION;
    if (!Number.isInteger(from) || from < 1 || from > VERSION) return { ok: false, problems: [`unsupported version ${from}`] };
    for (let v = from; v < VERSION; v++) raw = MIGRATIONS[v](raw);

    const values = defaults(), problems = [];
    for (const key of Object.keys(SCHEMA)) {
        const v = read(raw, key);
        if (v === undefined) continue;
        if (isValid(key, v)) values[key] = v;
        else problems.push(`${key}: ${JSON.stringify(v)} is not allowed`);
    }
    return { ok: true, values, raw, problems };
}

// Writes one key into a copy of raw, keeping everything the user added by hand.
export function withValue(raw, key, v) {
    const copy = JSON.parse(JSON.stringify(isObject(raw) ? raw : {}));
    const path = key.split("."), last = path.pop();
    let o = copy;
    for (const k of path) o = isObject(o[k]) ? o[k] : (o[k] = {});
    o[last] = v;
    copy.version = VERSION;
    return copy;
}
export const serialize = raw => JSON.stringify(raw, null, 2) + "\n";
