// Widget layouts: types, grid geometry, validation, presets and undo. Pure JS, tested in tests/layout.test.mjs.
// A widget is { id, type, style, anchor, x, y, w, h, options }. x and y count grid cells inwards from its anchor.
export const CELL = 40;
// Styles, and the smallest, usual and largest size in cells. The largest keeps a card a card: the picture behind stays visible.
export const TYPES = {
    clock: { styles: ["date", "time", "status"], min: [5, 3], size: [8, 4], max: [16, 8] },
    date: { styles: ["lines"], min: [5, 3], size: [8, 4], max: [14, 6] },
    lyrics: { styles: ["stack", "strip", "list", "blocks", "giant", "pile"], min: [8, 2], size: [16, 5], max: [24, 10] },
    music: { styles: ["strip", "cover"], min: [7, 2], size: [10, 2], max: [16, 12] },
    visualizer: { styles: ["bars", "steps"], min: [4, 2], size: [10, 3], max: [24, 6] },
    weather: { styles: ["block"], min: [5, 3], size: [6, 4], max: [10, 6] },
    calendar: { styles: ["block"], min: [7, 7], size: [8, 8], max: [12, 11] },
    battery: { styles: ["block"], min: [5, 3], size: [6, 3], max: [10, 5] },
    system: { styles: ["rows"], min: [6, 4], size: [8, 4], max: [14, 6] },
    note: { styles: ["block", "paper"], min: [4, 3], size: [8, 4], max: [16, 12] },
    password: { styles: ["block"], min: [6, 2], size: [12, 2], max: [16, 2] },
    picture: { styles: ["fill", "whole"], min: [2, 2], size: [8, 6], max: [20, 14] },
};
// A strip is one line; more height would only be empty.
const LOW = 2;
export const largest = (type, style) => [TYPES[type].max[0], style === "strip" ? LOW : TYPES[type].max[1]];
export const restyle = (widget, style) => Object.assign({}, widget, { style, h: Math.min(widget.h, largest(widget.type, style)[1]) });
export const PLACES = ["desktop", "lock"];
export const PRESETS = ["cards", "column", "lyric", "empty"];
const COLUMNS = ["left", "center", "right"], ROWS = ["top", "middle", "bottom"];
const clamp = (v, lo, hi) => Math.max(lo, Math.min(Math.max(lo, hi), v));

// `cell` is the size of a cell in pixels, for a shell that is drawn larger or smaller.
export function grid(width, height, cell = CELL) { return { cols: Math.floor(width / cell), rows: Math.floor(height / cell) }; }

// Pixels in an area of any size. Widgets shrink and move only when the screen is too small for them.
export function rect(widget, width, height, cell = CELL) {
    const g = grid(width, height, cell), [row, col] = widget.anchor.split("-");
    const w = Math.min(widget.w, g.cols) * cell, h = Math.min(widget.h, g.rows) * cell;
    const place = (kind, names, offset, size, total) => kind === names[0] ? offset * cell : kind === names[2] ? total - size - offset * cell : Math.round((total - size) / 2) + offset * cell;
    return { x: clamp(place(col, COLUMNS, widget.x, w, width), 0, width - w), y: clamp(place(row, ROWS, widget.y, h, height), 0, height - h), w, h };
}
// Places a widget at a pixel position, snapped, and anchors it to the nearest third of the screen.
export function place(widget, x, y, w, h, width, height, cell = CELL) {
    const g = grid(width, height, cell), { min } = TYPES[widget.type], max = largest(widget.type, widget.style);
    const cw = clamp(Math.round(w / cell), min[0], Math.min(max[0], g.cols)), ch = clamp(Math.round(h / cell), min[1], Math.min(max[1], g.rows));
    const pw = cw * cell, ph = ch * cell;
    const px = clamp(x, 0, width - pw), py = clamp(y, 0, height - ph);
    const third = (p, size, total) => { const c = (p + size / 2) / total; return c < 1 / 3 ? 0 : c > 2 / 3 ? 2 : 1; };
    const ci = third(px, pw, width), ri = third(py, ph, height);
    const offset = (i, p, size, total) => i === 0 ? Math.round(p / cell) : i === 2 ? Math.round((total - size - p) / cell) : Math.round((p - (total - size) / 2) / cell);
    return Object.assign({}, widget, { anchor: `${ROWS[ri]}-${COLUMNS[ci]}`, x: offset(ci, px, pw, width), y: offset(ri, py, ph, height), w: cw, h: ch });
}
// Lines where the widget meets another widget's edge or centre, or the middle of the screen.
export function guides(r, others, width, height) {
    const marks = (p, size) => [p, p + size / 2, p + size];
    const found = (mine, theirs) => [...new Set(theirs.filter(t => mine.some(m => Math.abs(m - t) < 1)))];
    const xs = [width / 2], ys = [height / 2];
    for (const o of others) { xs.push(...marks(o.x, o.w)); ys.push(...marks(o.y, o.h)); }
    return { x: found(marks(r.x, r.w), xs), y: found(marks(r.y, r.h), ys) };
}

const make = (type, style, anchor, x, y, w, h, options = {}) => ({ type, style, anchor, x, y, w, h, options });
const BUILT_IN = {
    cards: [make("clock", "date", "bottom-left", 0, 0, 8, 4), make("weather", "block", "bottom-left", 8, 0, 6, 4), make("music", "strip", "bottom-left", 0, 4, 14, 2)],
    column: [make("clock", "date", "bottom-right", 0, 0, 8, 4), make("weather", "block", "bottom-right", 0, 4, 8, 3), make("calendar", "block", "bottom-right", 0, 7, 8, 8), make("music", "strip", "bottom-right", 0, 15, 8, 2)],
    lyric: [make("lyrics", "stack", "bottom-left", 0, 2, 16, 5), make("music", "strip", "bottom-left", 0, 0, 16, 2)],
    empty: [],
};
// The lock screen is one column in the middle: the time, the password, the song.
const LOCK = [make("clock", "status", "middle-center", 0, -2, 12, 6), make("password", "block", "middle-center", 0, 2, 12, 2), make("music", "strip", "middle-center", 0, 4, 12, 2)];
// What version 1 started with. A place that was never changed from it gets today's layout.
const V1 = {
    desktop: [["lyrics", "giant", "middle-left", 1, 0, 32, 14], ["music", "strip", "bottom-left", 0, 0, 10, 2]],
    lock: [["clock", "giant", "bottom-left", 1, 1, 30, 11], ["date", "lines", "top-left", 1, 2, 12, 4], ["music", "strip", "bottom-right", 0, 0, 10, 2], ["password", "block", "top-right", 0, 1, 12, 2]],
};
const untouched = (place, widgets) => JSON.stringify(widgets.map(w => [w?.type, w?.style, w?.anchor, w?.x, w?.y, w?.w, w?.h])) === JSON.stringify(V1[place]);
let serial = 0;
export function newId(taken) {
    let id;
    do id = `w${++serial}`; while (taken.includes(id));
    return id;
}
function withIds(widgets) {
    const ids = [];
    return widgets.map(w => { const id = newId(ids); ids.push(id); return Object.assign(JSON.parse(JSON.stringify(w)), { id }); });
}
export function preset(name) { return withIds(BUILT_IN[name] ?? []); }
// The lock screen always has exactly one password field; the desktop never has one.
export function settle(place, widgets) {
    const isPassword = w => w.type === "password", own = widgets.find(isPassword);
    const kept = widgets.filter(w => !isPassword(w) || (place === "lock" && w === own));
    if (place !== "lock" || own) return kept;
    return [...kept, Object.assign(make("password", "block", "middle-center", 0, 2, 12, 2), { id: newId(kept.map(w => w.id)) })];
}
export function defaults() { return { desktop: preset("cards"), lock: withIds(LOCK) }; }

export function clean(widget) {
    const t = TYPES[widget?.type];
    if (!t) return null;
    if (![widget.x, widget.y, widget.w, widget.h].every(Number.isInteger)) return null;
    if (!/^(top|middle|bottom)-(left|center|right)$/.test(widget.anchor)) return null;
    const options = {}, style = t.styles.includes(widget.style) ? widget.style : t.styles[0], max = largest(widget.type, style);
    for (const key of ["text", "path"]) if (typeof widget.options?.[key] === "string") options[key] = widget.options[key].slice(0, 2000);
    return {
        id: typeof widget.id === "string" ? widget.id : "", type: widget.type, style,
        anchor: widget.anchor, x: clamp(widget.x, -200, 200), y: clamp(widget.y, -200, 200), w: clamp(widget.w, t.min[0], max[0]), h: clamp(widget.h, t.min[1], max[1]), options,
    };
}
// Returns { ok, layout, dropped }. A place that is missing or unusable gets its built-in layout.
export function parse(text) {
    let raw;
    try { raw = text.trim() ? JSON.parse(text) : {}; } catch (e) { return { ok: false, layout: defaults(), dropped: 0 }; }
    if (raw === null || typeof raw !== "object" || ![1, 2].includes(raw.version ?? 1)) return { ok: false, layout: defaults(), dropped: 0 };
    const layout = defaults();
    let dropped = 0;
    for (const p of PLACES) {
        if (!Array.isArray(raw[p]) || ((raw.version ?? 1) === 1 && untouched(p, raw[p]))) continue;
        const good = raw[p].slice(0, 40).map(clean).filter(Boolean), seen = [];
        dropped += raw[p].length - good.length;
        for (const w of good) { if (!w.id || seen.includes(w.id)) w.id = newId([...seen, ...good.map(g => g.id)]); seen.push(w.id); }
        layout[p] = settle(p, good);
    }
    return { ok: true, layout, dropped };
}
export const serialize = layout => JSON.stringify(Object.assign({ version: 2 }, layout), null, 2) + "\n";

// History as plain values: { past, now, next }.
export const begin = now => ({ past: [], now, next: [] });
export const commit = (h, now) => ({ past: [...h.past, h.now].slice(-100), now, next: [] });
export const undo = h => h.past.length ? { past: h.past.slice(0, -1), now: h.past[h.past.length - 1], next: [h.now, ...h.next] } : h;
export const redo = h => h.next.length ? { past: [...h.past, h.now], now: h.next[0], next: h.next.slice(1) } : h;
