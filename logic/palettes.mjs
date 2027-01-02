// The colours of every palette, dark and light. Pure JS, tested in tests/palettes.test.mjs.
// The roles keep their names in the light mode: `ink` is what the shapes are made of and `paper` is what is written on it.
import { hexToRgb, rgbToHex, rgbToOklch, oklchToHex, contrast } from "./accent.mjs";

// The mass, a step away from it, one more step, and quiet text.
export const DARK = {
    midnight: ["#0b0b12", "#181823", "#20202d", "#8d8a9b"],
    black: ["#000000", "#141414", "#1d1d1d", "#8c8c8c"],
    graphite: ["#17181a", "#25272a", "#2d3033", "#9c9ea3"],
    forest: ["#0a120d", "#15211a", "#1d2c23", "#87988d"],
    wine: ["#150a0f", "#26141b", "#301b24", "#a28c94"],
    ocean: ["#08111a", "#13212e", "#1a2b3b", "#8797a8"],
};
export const LIGHT = {
    midnight: ["#f4f2f9", "#e5e2ee", "#dad6e6", "#5d596c"],
    black: ["#ffffff", "#ececec", "#e1e1e1", "#5f5f5f"],
    graphite: ["#eceef0", "#dcdfe2", "#d1d5d9", "#53575d"],
    forest: ["#eef6ef", "#dce9de", "#cfe0d3", "#4a5c52"],
    wine: ["#faf0f3", "#f0dfe5", "#e7d2da", "#6c4f58"],
    ocean: ["#ecf4fa", "#dae6f0", "#ccdbe8", "#4a5c6c"],
};
const REST = {
    dark: { paper: "#f4f1f3", paperSunk: "#d3ced4", danger: "#ff4d4d" },
    light: { paper: "#17151d", paperSunk: "#3a3743", danger: "#c4202c" },
};
// Saturation and lightness of a palette made from the accent.
const STEPS = { dark: [[.32, .05], [.26, .11], [.24, .145], [.1, .6]], light: [[.55, .955], [.42, .9], [.36, .86], [.16, .35]] };

export function hsl([r, g, b]) {
    const max = Math.max(r, g, b), min = Math.min(r, g, b), d = max - min, l = (max + min) / 2;
    const h = !d ? 0 : max === r ? ((g - b) / d + 6) % 6 : max === g ? (b - r) / d + 2 : (r - g) / d + 4;
    return [h / 6, !d ? 0 : d / (1 - Math.abs(2 * l - 1)), l];
}
function fromHsl(h, s, l) {
    const a = s * Math.min(l, 1 - l), f = n => { const k = (n + h * 12) % 12; return l - a * Math.max(-1, Math.min(k - 3, 9 - k, 1)); };
    return rgbToHex([f(0), f(8), f(4)]);
}
export function tinted(accent, light) {
    const [h, s] = hsl(hexToRgb(accent)), full = Math.min(1, s * 1.5);
    return STEPS[light ? "light" : "dark"].map(([part, l]) => fromHsl(h, part * full, l));
}
// The same hue, only as dark as it takes to read it on a light ground and to read the ground on it.
export function deepen(hex, ground = "#ececec") {
    let [L, C, h] = rgbToOklch(hexToRgb(hex)), result = hex;
    for (L = Math.min(L, .66); contrast(result, ground) < 4.5 && L > 0; L -= .01) result = oklchToHex([L, C, h]);
    return result;
}
// Every colour of one look. `accent` is the one chosen; in the light mode a deeper one comes back.
export function look(name, light, accent) {
    const steps = name === "wallpaper" ? tinted(accent, light) : (light ? LIGHT : DARK)[name] ?? (light ? LIGHT : DARK).midnight;
    return Object.assign({ ink: steps[0], raised: steps[1], high: steps[2], muted: steps[3], accent: light ? deepen(accent) : accent, light }, REST[light ? "light" : "dark"]);
}
// Whether the light mode is on: by choice, or by day, which is when the night light would be off.
export const isLight = (mode, night) => mode === "light" || mode === "auto" && !night;
