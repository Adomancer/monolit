// Monitors: what they can do, and the Lua that sets them. Pure JS, tested in tests/displays.test.mjs.
const num = v => Number(Number(v).toFixed(2));

// From `hyprctl monitors all -j`.
export function read(list) {
    return (Array.isArray(list) ? list : []).map(m => {
        const modes = (m.availableModes ?? []).map(t => /^(\d+)x(\d+)@([\d.]+)/.exec(t)).filter(Boolean).map(r => ({ w: Number(r[1]), h: Number(r[2]), hz: num(r[3]) }));
        if (!modes.some(x => x.w === m.width && x.h === m.height)) modes.unshift({ w: m.width, h: m.height, hz: num(m.refreshRate) });
        const near = modes.filter(x => x.w === m.width && x.h === m.height).sort((a, b) => Math.abs(a.hz - m.refreshRate) - Math.abs(b.hz - m.refreshRate))[0];
        return { name: m.name, about: m.description || m.name, modes, now: { w: m.width, h: m.height, hz: near.hz, scale: m.scale, turn: m.transform ?? 0, place: `${m.x}x${m.y}` } };
    });
}
// Largest first, each once.
export function sizes(modes) {
    const seen = [];
    for (const m of modes) if (!seen.some(s => s.w === m.w && s.h === m.h)) seen.push({ w: m.w, h: m.h });
    return seen.sort((a, b) => b.w * b.h - a.w * a.h || b.w - a.w);
}
export function rates(modes, w, h) {
    return modes.filter(m => m.w === w && m.h === h).map(m => m.hz).filter((v, i, all) => all.indexOf(v) === i).sort((a, b) => b - a);
}
// Hyprland counts in 120ths, and only takes a scale that leaves whole pixels on both sides.
// Less than 600 pixels in height would not hold a settings window to change it back.
export function scales(w, h) {
    const found = [];
    for (let n = 60; n <= 360; n++) if (w * 120 % n === 0 && h * 120 % n === 0 && Math.min(w, h) * 120 / n >= 600 && Math.max(w, h) * 120 / n <= 7680) found.push(n / 120);
    return found.length ? found : [1];
}
export const nearest = (options, value) => options.reduce((best, o, i) => Math.abs(o - value) < Math.abs(options[best] - value) ? i : best, 0);
// The size things appear at: what remains after scaling, turned with the screen.
export function logical(d) {
    const w = Math.round(d.w / d.scale), h = Math.round(d.h / d.scale);
    return d.turn % 2 ? [h, w] : [w, h];
}
// A new resolution keeps the rate and scale as close as the monitor allows.
export function resize(d, modes, w, h) {
    const hz = rates(modes, w, h), fits = scales(w, h);
    return Object.assign({}, d, { w, h, hz: hz[nearest(hz, d.hz)], scale: fits[nearest(fits, d.scale)] });
}
export const same = (a, b) => a.w === b.w && a.h === b.h && Math.abs(a.hz - b.hz) < .02 && Math.abs(a.scale - b.scale) < .005 && a.turn === b.turn && a.place === b.place;

export const PLACES = ["auto-left", "auto-right", "auto-up", "auto-down"];
const okay = (name, d) => /^[\w.-]{1,64}$/.test(name) && [d?.w, d?.h, d?.hz, d?.scale].every(v => Number.isFinite(v) && v > 0) && Number.isInteger(d.turn) && d.turn >= 0 && d.turn < 8 && /^(auto|auto-(left|right|up|down)|-?\d+x-?\d+)$/.test(d.place);
export function lua(name, d) {
    if (!okay(name, d)) return "";
    return `hl.monitor({ output = "${name}", mode = "${d.w}x${d.h}@${d.hz}", position = "${d.place}", scale = ${Number(d.scale.toFixed(6))}, transform = ${d.turn} })`;
}
// monitors.json: { version, monitors: { name: settings } }. Anything unusable is left out.
export function parse(text) {
    const out = {};
    let raw;
    try { raw = JSON.parse(text || "{}"); } catch (e) { return out; }
    for (const name of Object.keys(raw?.monitors ?? {})) if (okay(name, raw.monitors[name])) out[name] = raw.monitors[name];
    return out;
}
export const serialize = monitors => JSON.stringify({ version: 1, monitors }, null, 2) + "\n";
