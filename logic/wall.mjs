// The wallpapers as a wall of bricks. Pure JS, tested in tests/wall.test.mjs.
const SHAPES = [1.78, 1.2, 1.5, 1, 1.35, 1.65];
// Every picture keeps its own shape, so that the wall looks laid by hand and not like a grid.
function shape(path) { let h = 7; for (let i = 0; i < path.length; i++) h = (h * 31 + path.charCodeAt(i)) >>> 0; return SHAPES[h % SHAPES.length]; }

// Rows of the same length, filled from left to right, so that neighbours in `paths` are neighbours on the wall.
// Returns { rows, h, top, length, bricks: [{ row, x, w }] }, x counted from the start of the wall.
export function build(paths, width, height, gap) {
    const h = Math.floor((height - gap * 5) / 4), rows = Math.max(2, Math.min(4, Math.floor(paths.length / 3)));
    const ends = Array(rows).fill(0), bricks = paths.map(p => {
        const row = ends.indexOf(Math.min(...ends)), w = h * shape(p), x = ends[row];
        ends[row] += w + gap;
        return { row, x, w };
    });
    // The ends are made even, unless there is hardly anything.
    const length = Math.max(0, Math.max(...ends) - gap), even = paths.length >= rows * 3;
    for (const b of bricks) {
        const f = even ? (length + gap) / ends[b.row] : 1, from = Math.round(b.x * f);
        b.w = Math.round((b.x + b.w + gap) * f) - gap - from;
        b.x = from;
    }
    return { rows, h, gap, width, height, length, top: Math.round((height - rows * (h + gap) + gap) / 2), bricks };
}
const middle = b => b.x + b.w / 2;
// Where everything lies on the screen while `chosen` is large: it covers two rows, and those rows make room for it.
// Returns { big, spots: [{ x, y, w, h }] }.
export function lay(wall, chosen) {
    const { rows, h, gap, width, length, top, bricks } = wall, one = bricks[chosen];
    if (!one) return { big: null, spots: [] };
    const cx = middle(one), limit = (v, a, b) => Math.max(a, Math.min(b, v));
    const from = length + gap * 2 <= width ? (length - width) / 2 : limit(cx - width / 2, -gap, length + gap - width);
    const upper = one.row < rows / 2 ? one.row : one.row - 1, bh = h * 2 + gap, bw = Math.round(bh * width / wall.height);
    const big = { x: Math.round(limit(cx - from - bw / 2, gap, width - bw - gap)), y: top + upper * (h + gap), w: bw, h: bh };
    const spots = bricks.map(b => ({ x: Math.round(b.x - from), y: top + b.row * (h + gap), w: b.w, h }));
    for (const row of [upper, upper + 1]) {
        const rest = bricks.map((b, i) => i).filter(i => bricks[i].row === row && i !== chosen);
        let left = big.x, right = big.x + bw + gap;
        for (const i of rest.filter(i => middle(bricks[i]) < cx).reverse()) left = spots[i].x = left - gap - spots[i].w;
        for (const i of rest.filter(i => middle(bricks[i]) >= cx)) { spots[i].x = right; right += spots[i].w + gap; }
    }
    spots[chosen] = big;
    return { big, spots };
}
// The next picture in a direction: along the row, or the nearest one in the row above or below.
export function step(wall, chosen, dx, dy) {
    const one = wall.bricks[chosen];
    if (!one) return chosen;
    let best = chosen, least = Infinity;
    wall.bricks.forEach((b, i) => {
        const away = middle(b) - middle(one);
        if (i === chosen || b.row !== one.row + dy || dx && away * dx <= 0) return;
        if (Math.abs(away) < least) { least = Math.abs(away); best = i; }
    });
    return best;
}
// The one nearest to a place `by` further along the same row.
export function leap(wall, chosen, by) {
    const one = wall.bricks[chosen];
    if (!one) return chosen;
    const goal = middle(one) + by, row = wall.bricks.map((b, i) => i).filter(i => wall.bricks[i].row === one.row);
    return row.reduce((a, i) => Math.abs(middle(wall.bricks[i]) - goal) < Math.abs(middle(wall.bricks[a]) - goal) ? i : a, chosen);
}
