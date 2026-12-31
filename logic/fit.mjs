// The largest size at which words, wrapped into lines, fill a box. Pure JS, tested in tests/lyrics.test.mjs.
// widths are measured at size 100.
export function wrap(widths, space, size, width) {
    let rows = 1, x = 0;
    for (const w of widths) {
        const real = w * size / 100;
        if (real > width) return Infinity;
        if (x > 0 && x + space * size / 100 + real > width) { rows++; x = 0; }
        x += (x > 0 ? space * size / 100 : 0) + real;
    }
    return rows;
}
export function fit(widths, space, width, height, lineHeight, min, max) {
    let lo = min, hi = max;
    while (hi - lo > 1) {
        const mid = Math.floor((lo + hi) / 2);
        if (wrap(widths, space, mid, width) * mid * lineHeight <= height) lo = mid; else hi = mid;
    }
    return lo;
}
