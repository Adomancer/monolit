// Widget layouts: types, grid geometry, validation, presets and undo. Pure JS, tested in tests/layout.test.mjs.
// A widget is { id, type, style, anchor, x, y, w, h, options }. x and y count grid cells inwards from its anchor.
export const CELL = 40;
export const TYPES = {
    clock: { styles: ["giant", "stack", "block"], min: [4, 2], size: [16, 6] },
    date: { styles: ["lines", "block"], min: [5, 2], size: [10, 4] },
    lyrics: { styles: ["giant", "stack", "strip"], min: [8, 1], size: [26, 9] },
    music: { styles: ["strip", "cover"], min: [6, 2], size: [10, 2] },
    visualizer: { styles: ["bars", "steps"], min: [4, 1], size: [12, 3] },
    weather: { styles: ["giant", "block"], min: [4, 2], size: [8, 3] },
    calendar: { styles: ["block", "open"], min: [7, 7], size: [8, 8] },
    battery: { styles: ["block", "giant"], min: [4, 2], size: [8, 3] },
    system: { styles: ["rows", "numbers"], min: [5, 2], size: [8, 3] },
    note: { styles: ["block", "paper"], min: [4, 2], size: [8, 4] },
    password: { styles: ["block"], min: [6, 2], size: [12, 2] },
    picture: { styles: ["fill", "whole"], min: [2, 2], size: [8, 6] },
};
export const PLACES = ["desktop", "lock"];
export const PRESETS = ["poster", "corner", "lyric", "empty"];
const COLUMNS = ["left", "center", "right"], ROWS = ["top", "middle", "bottom"];
const clamp = (v, lo, hi) => Math.max(lo, Math.min(Math.max(lo, hi), v));

export function grid(width, height) { return { cols: Math.floor(width / CELL), rows: Math.floor(height / CELL) }; }

// Pixels on a screen of any size. Widgets shrink and move only when the screen is too small for them.
export function rect(widget, width, height) {
    const g = grid(width, height), [row, col] = widget.anchor.split("-");
    const w = Math.min(widget.w, g.cols) * CELL, h = Math.min(widget.h, g.rows) * CELL;
    const place = (kind, names, offset, size, total) => kind === names[0] ? offset * CELL : kind === names[2] ? total - size - offset * CELL : Math.round((total - size) / 2) + offset * CELL;
    return { x: clamp(place(col, COLUMNS, widget.x, w, width), 0, width - w), y: clamp(place(row, ROWS, widget.y, h, height), 0, height - h), w, h };
}
// Places a widget at a pixel position, snapped, and anchors it to the nearest third of the screen.
export function place(widget, x, y, w, h, width, height) {
    const g = grid(width, height), [mw, mh] = TYPES[widget.type].min;
    const cw = clamp(Math.round(w / CELL), mw, g.cols), ch = clamp(Math.round(h / CELL), mh, g.rows);
    const pw = cw * CELL, ph = ch * CELL;
    const px = clamp(x, 0, width - pw), py = clamp(y, 0, height - ph);
    const third = (p, size, total) => { const c = (p + size / 2) / total; return c < 1 / 3 ? 0 : c > 2 / 3 ? 2 : 1; };
    const ci = third(px, pw, width), ri = third(py, ph, height);
    const offset = (i, p, size, total) => i === 0 ? Math.round(p / CELL) : i === 2 ? Math.round((total - size - p) / CELL) : Math.round((p - (total - size) / 2) / CELL);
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
    poster: [make("clock", "giant", "bottom-left", 1, 1, 30, 11), make("date", "lines", "top-left", 1, 2, 12, 4), make("music", "strip", "bottom-right", 0, 0, 10, 2)],
    corner: [make("clock", "block", "bottom-right", 0, 4, 8, 4), make("date", "block", "bottom-right", 0, 0, 8, 4), make("weather", "block", "bottom-right", 8, 0, 8, 4)],
    lyric: [make("lyrics", "giant", "middle-left", 1, 0, 32, 14), make("music", "strip", "bottom-left", 0, 0, 10, 2)],
    empty: [],
};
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
    return [...kept, Object.assign(make("password", "block", "top-right", 0, 1, 12, 2), { id: newId(kept.map(w => w.id)) })];
}
export function defaults() { return { desktop: preset("lyric"), lock: settle("lock", preset("poster")) }; }

export function clean(widget) {
    const t = TYPES[widget?.type];
    if (!t) return null;
    if (![widget.x, widget.y, widget.w, widget.h].every(Number.isInteger)) return null;
    if (!/^(top|middle|bottom)-(left|center|right)$/.test(widget.anchor)) return null;
    const options = {};
    for (const key of ["text", "path"]) if (typeof widget.options?.[key] === "string") options[key] = widget.options[key].slice(0, 2000);
    return {
        id: typeof widget.id === "string" ? widget.id : "", type: widget.type, style: t.styles.includes(widget.style) ? widget.style : t.styles[0],
        anchor: widget.anchor, x: clamp(widget.x, -200, 200), y: clamp(widget.y, -200, 200), w: clamp(widget.w, t.min[0], 200), h: clamp(widget.h, t.min[1], 200), options,
    };
}
// Returns { ok, layout, dropped }. A place that is missing or unusable gets its built-in layout.
export function parse(text) {
    let raw;
    try { raw = text.trim() ? JSON.parse(text) : {}; } catch (e) { return { ok: false, layout: defaults(), dropped: 0 }; }
    if (raw === null || typeof raw !== "object" || (raw.version ?? 1) !== 1) return { ok: false, layout: defaults(), dropped: 0 };
    const layout = defaults();
    let dropped = 0;
    for (const p of PLACES) {
        if (!Array.isArray(raw[p])) continue;
        const good = raw[p].slice(0, 40).map(clean).filter(Boolean), seen = [];
        dropped += raw[p].length - good.length;
        for (const w of good) { if (!w.id || seen.includes(w.id)) w.id = newId([...seen, ...good.map(g => g.id)]); seen.push(w.id); }
        layout[p] = settle(p, good);
    }
    return { ok: true, layout, dropped };
}
export const serialize = layout => JSON.stringify(Object.assign({ version: 1 }, layout), null, 2) + "\n";

// History as plain values: { past, now, next }.
export const begin = now => ({ past: [], now, next: [] });
export const commit = (h, now) => ({ past: [...h.past, h.now].slice(-100), now, next: [] });
export const undo = h => h.past.length ? { past: h.past.slice(0, -1), now: h.past[h.past.length - 1], next: [h.now, ...h.next] } : h;
export const redo = h => h.next.length ? { past: [...h.past, h.now], now: h.next[0], next: h.next.slice(1) } : h;
