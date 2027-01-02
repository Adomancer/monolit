import test from "node:test";
import assert from "node:assert/strict";
import { plan, pillar, stone, stage, spread, order, ids, under } from "../logic/overview.mjs";

const size = (width, height) => ({ width, height, margin: 12, gap: 12, base: 152, column: 120 });
test("the pillars fit on every screen", () => {
    for (const [w, h] of [[1920, 1080], [1366, 768], [3440, 1440], [1080, 1920]]) for (let n = 1; n <= 12; n++) for (const open of [0, n - 1]) {
        const p = plan(n, size(w, h)), all = Array.from({ length: n }, (_, i) => pillar(p, 12, i, open)), says = `${w}x${h} ${n}`;
        assert.ok(all[0].x >= 11.9 && all[n - 1].x + all[n - 1].w <= w - 11.9, says);
        all.slice(1).forEach((a, i) => assert.ok(Math.abs(a.x - all[i].x - all[i].w - 12) < .01, says));
        const st = stage(p, all[open].x, all[open].w);
        assert.ok(st.y >= 11.9, `${says} ${st.y}`); assert.ok(Math.abs(st.w / st.h - w / h) < .01);
    }
});
test("a pillar grows with its windows and stays on the screen", () => {
    const p = plan(5, size(1920, 1080));
    assert.equal(stone(p, 12, 0, 120, 0, 2, 72).h, 72);
    assert.equal(stone(p, 12, 0, 120, 0, 2, 72).y + 72, p.floor);
    for (const n of [1, 9, 40]) assert.ok(stone(p, 12, 0, 120, n - 1, n, 72).y >= 11.9, n);
});
test("windows lie in the small desktop as on the screen", () => {
    assert.deepEqual(spread({ x: 1920 + 960, y: 540, w: 960, h: 540 }, { x: 1920, y: 0, w: 1920 }, { x: 100, y: 50, w: 960, h: 540 }), { x: 580, y: 320, w: 480, h: 270 });
});
test("order and workspaces", () => {
    const w = (id, x, y, floating = 0) => ({ id, x, y, floating });
    assert.deepEqual(order([w("d", 0, 0, 1), w("c", 900, 5), w("b", 0, 500), w("a", 0, 0)]).map(x => x.id), ["a", "b", "c", "d"]);
    assert.deepEqual(ids([{ id: 1, state: "used" }, { id: 2, state: "empty" }]), [1, 2]);
    assert.deepEqual(ids([{ id: 1, state: "used" }, { id: 7, state: "active" }]), [1, 7, 8]);
    assert.deepEqual([5, 105, 200].map(x => under([{ x: 0, w: 100 }, { x: 110, w: 100 }], x)), [0, -1, 1]);
});
