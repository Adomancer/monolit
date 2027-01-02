import test from "node:test";
import assert from "node:assert/strict";
import { build, lay, step, leap } from "../logic/wall.mjs";

const W = 1920, H = 1080, GAP = 12, names = n => Array.from({ length: n }, (_, i) => `/p/picture-${i * 7919}.jpg`), wall = n => build(names(n), W, H, GAP);
const apart = (a, b) => a.x + a.w <= b.x || b.x + b.w <= a.x || a.y + a.h <= b.y || b.y + b.h <= a.y;

test("nothing overlaps, whichever is chosen", () => {
    for (const n of [1, 2, 5, 11, 12, 40, 185]) for (let c = 0; c < n; c += n > 40 ? 9 : 1) {
        const { spots } = lay(wall(n), c);
        for (let i = 0; i < n; i++) for (let k = i + 1; k < n; k++) assert.ok(apart(spots[i], spots[k]), `${n} ${c}: ${i} ${k}`);
    }
});
test("the chosen one is whole on the screen and shaped like it", () => {
    for (const n of [1, 3, 12, 185]) for (let c = 0; c < n; c++) {
        const { big } = lay(wall(n), c);
        assert.ok(big.x >= 0 && big.x + big.w <= W && big.y >= 0 && big.y + big.h <= H, `${n} ${c}`);
        assert.ok(Math.abs(big.w / big.h - W / H) < .01);
    }
});
test("a long wall has no holes on the screen", () => {
    const w = wall(185);
    for (let c = 0; c < 185; c++) {
        const { spots } = lay(w, c);
        for (let y = 100; y < H; y += 268) {
            const row = spots.filter(s => s.y <= y && s.y + s.h > y).sort((a, b) => a.x - b.x);
            let at = 0;
            for (const s of row) { if (s.x + s.w < 0 || at >= W) continue; assert.ok(s.x - at <= GAP + 1, `${c} row at ${y}: hole ${at}..${s.x}`); at = s.x + s.w; }
            assert.ok(at >= W - GAP - 1, `${c} row at ${y} ends at ${at}`);
        }
    }
});
test("the arrows reach every picture, and the edges hold", () => {
    for (const n of [1, 2, 7, 185]) {
        const w = wall(n), seen = new Set([0]), todo = [0];
        while (todo.length) { const i = todo.pop(); for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const k = step(w, i, dx, dy); if (!seen.has(k)) { seen.add(k); todo.push(k); } } }
        assert.equal(seen.size, n);
    }
    const w = wall(185); assert.equal(step(w, 0, -1, 0), 0); assert.equal(step(w, 0, 0, -1), 0);
    assert.equal(step(w, step(w, 50, 1, 0), -1, 0), 50);
});
test("a leap goes about as far as asked", () => {
    const w = wall(185), i = leap(w, 0, W); assert.ok(Math.abs(w.bricks[i].x - W) < 500); assert.equal(w.bricks[i].row, 0); assert.equal(leap(w, 0, -W), 0);
});
test("an empty folder is no wall", () => { const w = wall(0); assert.deepEqual(lay(w, 0), { big: null, spots: [] }); assert.equal(step(w, 0, 1, 0), 0); });
