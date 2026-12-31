// Memilih warna aksen dari palet wallpaper. JS murni, dites di tests/aksen.test.mjs.
export const HITAM = "#0b0b12";
export const CADANGAN = "#ff6b4a"; // untuk wallpaper tanpa warna
const KROMA_MIN = 0.035;

const klem = (x, a, b) => Math.min(b, Math.max(a, x));
const keLinear = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
const keSrgb = v => v <= 0.0031308 ? v * 12.92 : 1.055 * Math.pow(v, 1 / 2.4) - 0.055;

export function hexKeRgb(hex) {
    const n = parseInt(hex.slice(1, 7), 16);
    return [(n >> 16 & 255) / 255, (n >> 8 & 255) / 255, (n & 255) / 255];
}
export function rgbKeHex(rgb) {
    return "#" + rgb.map(v => Math.round(klem(v, 0, 1) * 255).toString(16).padStart(2, "0")).join("");
}
export function rgbKeOklch([r, g, b]) {
    r = keLinear(r); g = keLinear(g); b = keLinear(b);
    const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    const A = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s;
    const B = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s;
    return [0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s, Math.hypot(A, B), Math.atan2(B, A)];
}
function oklchKeLinear([L, C, h]) {
    const A = C * Math.cos(h), B = C * Math.sin(h);
    const l = Math.pow(L + 0.3963377774 * A + 0.2158037573 * B, 3);
    const m = Math.pow(L - 0.1055613458 * A - 0.0638541728 * B, 3);
    const s = Math.pow(L - 0.0894841775 * A - 1.2914855480 * B, 3);
    return [4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
        -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
        -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s];
}
// Kroma diturunkan sampai warnanya bisa ditampilkan layar.
export function oklchKeHex([L, C, h]) {
    for (; ; C -= 0.004) {
        const lin = oklchKeLinear([L, Math.max(0, C), h]);
        if (C <= 0 || lin.every(v => v >= -0.0005 && v <= 1.0005))
            return rgbKeHex(lin.map(v => keSrgb(klem(v, 0, 1))));
    }
}
export function luminans(hex) {
    const [r, g, b] = hexKeRgb(hex).map(keLinear);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}
export function kontras(a, b) {
    const x = luminans(a), y = luminans(b);
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
}
// Warna yang jenuh dan cukup terang menang; hitam dan putih kotor tidak ikut.
export function pilihAksen(palet, latar = HITAM) {
    let terbaik = null, nilai = 0;
    for (const hex of palet) {
        const lch = rgbKeOklch(hexKeRgb(hex));
        if (lch[1] < KROMA_MIN) continue;
        const n = Math.min(lch[1], 0.2) * (1 - 0.9 * Math.abs(lch[0] - 0.7));
        if (n > nilai) { nilai = n; terbaik = lch; }
    }
    if (!terbaik) return CADANGAN;
    let L = klem(terbaik[0], 0.72, 0.82);
    const C = klem(terbaik[1], 0.11, 0.19);
    let hasil = oklchKeHex([L, C, terbaik[2]]);
    while (kontras(hasil, latar) < 4.5 && L < 0.95)
        hasil = oklchKeHex([L += 0.02, C, terbaik[2]]);
    return hasil;
}
