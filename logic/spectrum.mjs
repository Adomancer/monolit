// The wallpapers in the order of their colours. Pure JS, tested in tests/spectrum.test.mjs.
import { hexToRgb, rgbToOklch, oklchToHex } from "./accent.mjs";

const GREY = .03, START = .2;      // where red begins, in radians
// What a picture looks like from afar: [lightness, chroma, hue]. Colourful parts decide the hue.
export function tone(colors) {
    let a = 0, b = 0, c = 0, l = 0;
    for (const hex of colors) { const [L, C, h] = rgbToOklch(hexToRgb(hex)); a += C * C * Math.cos(h); b += C * C * Math.sin(h); c += C; l += L; }
    return [l / colors.length, c ? Math.hypot(a, b) / c : 0, Math.atan2(b, a)].map(v => Math.round(v * 1000) / 1000);
}
// The colour of its bar, a little stronger than the picture so that neighbours can be told apart.
export const paint = t => !t ? "" : t[1] < GREY ? oklchToHex([Math.min(.9, Math.max(.25, t[0])), t[1], t[2]]) : oklchToHex([Math.min(.84, Math.max(.42, t[0] + .08)), Math.min(.19, t[1] * 1.5), t[2]]);
// From red to pink, then the greys from dark to light, then what has not been looked at.
export function order(paths, tones) {
    const turn = h => (h - START + Math.PI * 4) % (Math.PI * 2);
    const key = p => { const t = tones[p]?.tone; return !t ? [2, 0] : t[1] < GREY ? [1, t[0]] : [0, turn(t[2])]; };
    return paths.map(p => ({ p, k: key(p) })).sort((x, y) => x.k[0] - y.k[0] || x.k[1] - y.k[1] || (x.p < y.p ? -1 : x.p > y.p ? 1 : 0)).map(x => x.p);
}
// Bars side by side across `width`, on whole pixels. The one at `at` is open, those next to it are on their way and stand
// apart by `gap`; the rest touch each other. `at` may lie between two. steps: the widths at distance 0, 1, 2, ...
// Returns [{ x, w }] with w 0 for those that find no room.
export function bars(count, at, width, gap, steps) {
    const bump = d => { const i = Math.floor(d); return i + 1 < steps.length ? steps[i] + (steps[i + 1] - steps[i]) * (d - i) : 0; };
    const least = 3, reach = steps.length - 1, extra = [];
    let sum = 0;
    for (let i = 0; i < count; i++) { extra[i] = bump(Math.abs(i - at)); if (extra[i] > 0) { extra[i] += gap; sum += extra[i]; } }
    // With very many, only those around the open one.
    const room = Math.max(reach * 2, Math.floor((width - sum) / least)), first = count <= room ? 0 : Math.max(0, Math.min(count - room, Math.round(at - room / 2))), last = Math.min(count, first + room);
    const n = last - first, base = Math.max(0, Math.min(steps[1] ?? least, (width - sum) / n));
    let x = Math.max(0, (width - sum - base * n) / 2);
    return Array.from({ length: count }, (_, i) => {
        if (i < first || i >= last) return { x: i < first ? 0 : width, w: 0 };
        const from = Math.round(x), to = Math.round(x += base + extra[i]);
        return { x: from, w: Math.max(1, to - from - (extra[i] > 0 ? gap : 0)) };
    });
}
export function parse(text) {
    try { const r = JSON.parse(text); return r && typeof r === "object" && !Array.isArray(r) ? r : {}; } catch (e) { return {}; }
}
