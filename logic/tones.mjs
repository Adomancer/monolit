// The wallpapers in the order of their colours. Pure JS, tested in tests/tones.test.mjs.
import { hexToRgb, rgbToOklch } from "./accent.mjs";

const GREY = .03, START = .2;      // where red begins, in radians
// What a picture looks like from afar: [lightness, chroma, hue]. Colourful parts decide the hue.
export function tone(colors) {
    let a = 0, b = 0, c = 0, l = 0;
    for (const hex of colors) { const [L, C, h] = rgbToOklch(hexToRgb(hex)); a += C * C * Math.cos(h); b += C * C * Math.sin(h); c += C; l += L; }
    return [l / colors.length, c ? Math.hypot(a, b) / c : 0, Math.atan2(b, a)].map(v => Math.round(v * 1000) / 1000);
}
// From red to pink, then the greys from dark to light, then what has not been looked at.
export function order(paths, tones) {
    const turn = h => (h - START + Math.PI * 4) % (Math.PI * 2);
    const key = p => { const t = tones[p]?.tone; return !t ? [2, 0] : t[1] < GREY ? [1, t[0]] : [0, turn(t[2])]; };
    return paths.map(p => ({ p, k: key(p) })).sort((x, y) => x.k[0] - y.k[0] || x.k[1] - y.k[1] || (x.p < y.p ? -1 : x.p > y.p ? 1 : 0)).map(x => x.p);
}
export function parse(text) {
    try { const r = JSON.parse(text); return r && typeof r === "object" && !Array.isArray(r) ? r : {}; } catch (e) { return {}; }
}
