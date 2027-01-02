// Pure JS, tested in tests/settings.test.mjs.
// A dragged area as whole pixels inside the screen, or null for a plain click.
export function area(x1, y1, x2, y2, width, height) {
    const lo = (a, b) => Math.max(0, Math.floor(Math.min(a, b))), hi = (a, b, max) => Math.min(max, Math.ceil(Math.max(a, b)));
    const x = lo(x1, x2), y = lo(y1, y2), w = hi(x1, x2, width) - x, h = hi(y1, y2, height) - y;
    return w < 5 || h < 5 ? null : { x, y, w, h };
}
// The topmost window under a point. windows: [{ x, y, w, h, floating, focus }] where focus 0 is the latest used.
export function windowAt(windows, x, y) {
    return windows.filter(r => x >= r.x && x < r.x + r.w && y >= r.y && y < r.y + r.h)
        .sort((a, b) => b.floating - a.floating || a.focus - b.focus)[0] ?? null;
}
export function fileName(date, extension) {
    const p = (n, l = 2) => String(n).padStart(l, "0");
    return `${date.getFullYear()}-${p(date.getMonth() + 1)}-${p(date.getDate())}_${p(date.getHours())}-${p(date.getMinutes())}-${p(date.getSeconds())}.${extension}`;
}
// "a.png" is drawn on in "a-edited.png", and that one in itself.
export const editedName = path => /-edited\.\w+$/.test(path) ? path : path.replace(/(\.\w+)?$/, "-edited$1");
