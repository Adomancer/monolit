// Screen time: seconds per app and per hour, for each day. Pure JS, tested in tests/usage.test.mjs.
// Only app names and durations are kept. `imported` holds what came from another shell, so importing again replaces it.
export const KEEP = 400;      // days
export const LIMITS = [0, 15, 30, 45, 60, 90, 120, 180, 240, 360];   // minutes
const two = n => String(n).padStart(2, "0");
export const dayKey = date => `${date.getFullYear()}-${two(date.getMonth() + 1)}-${two(date.getDate())}`;
export const fromKey = key => { const [y, m, d] = key.split("-").map(Number); return new Date(y, m - 1, d, 12); };
export const shift = (key, days) => { const d = fromKey(key); d.setDate(d.getDate() + days); return dayKey(d); };
export const empty = () => ({ version: 1, days: {}, imported: {}, limits: {}, told: {} });

const isObject = v => v !== null && typeof v === "object" && !Array.isArray(v);
const seconds = v => Number.isFinite(v) && v > 0 ? Math.round(v) : 0;
function cleanDays(days) {
    const out = {};
    if (!isObject(days)) return out;
    for (const key of Object.keys(days).filter(k => /^\d{4}-\d\d-\d\d$/.test(k)).sort().slice(-KEEP)) {
        const apps = {}, from = days[key];
        for (const id of Object.keys(isObject(from?.apps) ? from.apps : {})) if (seconds(from.apps[id])) apps[id] = seconds(from.apps[id]);
        out[key] = { apps, hours: Array.from({ length: 24 }, (_, h) => seconds(from?.hours?.[h])) };
    }
    return out;
}
// Returns null when the file cannot be read, so it is not overwritten.
export function parse(text) {
    let raw;
    try { raw = text.trim() ? JSON.parse(text) : {}; } catch (e) { return null; }
    if (!isObject(raw) || (raw.version ?? 1) !== 1) return null;
    const limits = {};
    for (const id of Object.keys(raw.limits ?? {})) if (seconds(raw.limits[id])) limits[id] = seconds(raw.limits[id]);
    return { version: 1, days: cleanDays(raw.days), imported: cleanDays(raw.imported), limits, told: isObject(raw.told) ? raw.told : {} };
}
export const serialize = data => JSON.stringify(data) + "\n";
export const withImport = (data, days) => Object.assign({}, data, { imported: cleanDays(days) });
export function withLimit(data, app, minutes) {
    const limits = Object.assign({}, data.limits), told = Object.assign({}, data.told);
    if (minutes > 0) limits[app] = minutes; else delete limits[app];
    delete told[app];
    return Object.assign({}, data, { limits, told });
}

// Adds the time between two moments, split where an hour or a day ends.
export function add(data, app, from, to) {
    if (!app || !(to > from)) return data;
    const days = Object.assign({}, data.days);
    while (from < to) {
        const at = new Date(from), next = new Date(at);
        next.setMinutes(60, 0, 0);
        const end = Math.min(to, Math.max(next.getTime(), from + 1)), key = dayKey(at), s = (end - from) / 1000;
        const old = days[key] ?? { apps: {}, hours: Array(24).fill(0) }, hours = old.hours.slice();
        hours[at.getHours()] += s;
        days[key] = { apps: Object.assign({}, old.apps, { [app]: (old.apps[app] ?? 0) + s }), hours };
        from = end;
    }
    return Object.assign({}, data, { days });
}
export function day(data, key) {
    const parts = [data.days[key], data.imported[key]].filter(Boolean), sum = {}, hours = Array(24).fill(0);
    for (const p of parts) {
        for (const id of Object.keys(p.apps)) sum[id] = (sum[id] ?? 0) + p.apps[id];
        p.hours.forEach((s, h) => { hours[h] += s; });
    }
    const apps = Object.keys(sum).map(id => ({ id, seconds: sum[id] })).sort((a, b) => b.seconds - a.seconds || a.id.localeCompare(b.id));
    return { key, total: apps.reduce((t, a) => t + a.seconds, 0), apps, hours: hours.map(s => Math.min(3600, s)) };
}
export const week = (data, last) => Array.from({ length: 7 }, (_, i) => day(data, shift(last, i - 6)));
// Of the days that have anything.
export function average(days) {
    const used = days.filter(d => d.total > 0);
    return used.length ? used.reduce((t, d) => t + d.total, 0) / used.length : 0;
}
// "3h 20m"; `words` are the letters of the language.
export function span(s, words) {
    const min = Math.floor(s / 60), h = Math.floor(min / 60);
    return h ? `${h}${words.h}${min % 60 ? ` ${min % 60}${words.m}` : ""}` : `${min}${words.m}`;
}
// Minutes of the limit an app has just gone past today, or 0. It is told once a day.
export function due(data, app, key) {
    const limit = data.limits[app];
    if (!limit || data.told[app] === key) return 0;
    return ((data.days[key]?.apps[app] ?? 0) + (data.imported[key]?.apps[app] ?? 0)) >= limit * 60 ? limit : 0;
}
export const markTold = (data, app, key) => Object.assign({}, data, { told: Object.assign({}, data.told, { [app]: key }) });
