// Picks the accent colour from a wallpaper palettete. Pure JS, tested in tests/accent.test.mjs.
export const INK = "#0b0b12";
export const FALLBACK = "#ff6b4a"; // for wallpapers without colour
const MIN_CHROMA = 0.035;

const clamp = (x, a, b) => Math.min(b, Math.max(a, x));
const toLinear = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
const toSrgb = v => v <= 0.0031308 ? v * 12.92 : 1.055 * Math.pow(v, 1 / 2.4) - 0.055;

export function hexToRgb(hex) {
    const n = parseInt(hex.slice(1, 7), 16);
    return [(n >> 16 & 255) / 255, (n >> 8 & 255) / 255, (n & 255) / 255];
}
export function rgbToHex(rgb) {
    return "#" + rgb.map(v => Math.round(clamp(v, 0, 1) * 255).toString(16).padStart(2, "0")).join("");
}
export function rgbToOklch([r, g, b]) {
    r = toLinear(r); g = toLinear(g); b = toLinear(b);
    const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    const A = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s;
    const B = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s;
    return [0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s, Math.hypot(A, B), Math.atan2(B, A)];
}
function oklchToLinear([L, C, h]) {
    const A = C * Math.cos(h), B = C * Math.sin(h);
    const l = Math.pow(L + 0.3963377774 * A + 0.2158037573 * B, 3);
    const m = Math.pow(L - 0.1055613458 * A - 0.0638541728 * B, 3);
    const s = Math.pow(L - 0.0894841775 * A - 1.2914855480 * B, 3);
    return [4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
        -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
        -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s];
}
// Lowers chroma until the colour fits in sRGB.
export function oklchToHex([L, C, h]) {
    for (; ; C -= 0.004) {
        const lin = oklchToLinear([L, Math.max(0, C), h]);
        if (C <= 0 || lin.every(v => v >= -0.0005 && v <= 1.0005))
            return rgbToHex(lin.map(v => toSrgb(clamp(v, 0, 1))));
    }
}
export function luminance(hex) {
    const [r, g, b] = hexToRgb(hex).map(toLinear);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}
export function contrast(a, b) {
    const x = luminance(a), y = luminance(b);
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
}
// Saturated, mid-light colours win; near-greys are ignored.
export function pickAccent(palette, background = INK) {
    let best = null, bestScore = 0;
    for (const hex of palette) {
        const lch = rgbToOklch(hexToRgb(hex));
        if (lch[1] < MIN_CHROMA) continue;
        const score = Math.min(lch[1], 0.2) * (1 - 0.9 * Math.abs(lch[0] - 0.7));
        if (score > bestScore) { bestScore = score; best = lch; }
    }
    if (!best) return FALLBACK;
    let L = clamp(best[0], 0.72, 0.82);
    const C = clamp(best[1], 0.11, 0.19);
    let result = oklchToHex([L, C, best[2]]);
    while (contrast(result, background) < 4.5 && L < 0.95)
        result = oklchToHex([L += 0.02, C, best[2]]);
    return result;
}
