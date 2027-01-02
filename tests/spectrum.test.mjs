import test from "node:test";
import assert from "node:assert/strict";
import { tone, paint, order, bars, parse } from "../logic/spectrum.mjs";

test("pictures stand in the order of their colours", () => {
    const of = (...c) => ({ tone: tone(c) });
    const tones = { blue: of("#2040c0", "#101010"), red: of("#c02020", "#808080"), white: of("#f0f0f0"), green: of("#20a040"), black: of("#101010", "#1a1a1a"), yellow: of("#e0c020") };
    assert.deepEqual(order(["white", "new", "blue", "green", "black", "red", "yellow"], tones), ["red", "yellow", "green", "blue", "black", "white", "new"]);
});
test("a colourful part decides, and every bar can be seen", () => {
    const [, , h] = tone(["#303030", "#404040", "#e03020"]);
    assert.ok(Math.abs(h - tone(["#e03020"])[2]) < .1);
    assert.match(paint(tone(["#000000"])), /^#[0-9a-f]{6}$/); assert.notEqual(paint(tone(["#000000"])), "#000000"); assert.equal(paint(undefined), "");
});
const steps = [460, 80, 60, 40, 24, 16, 8, 0];
test("the bars fill the width, whatever their number", () => {
    for (const n of [1, 2, 7, 60, 185, 400, 3000]) for (const at of [0, n / 2, n - 1]) {
        const all = bars(n, at, 1872, 2, steps), seen = all.filter(b => b.w > 0), last = seen[seen.length - 1];
        assert.ok(seen[0].x >= -.01 && last.x + last.w <= 1872.01, `${n} ${at} ${last.x + last.w}`);
        seen.slice(1).forEach((b, i) => assert.ok(b.x >= seen[i].x + seen[i].w, `${n} ${at}`));
        assert.ok(seen.every(b => b.w >= 1)); assert.ok(all[Math.round(at)]?.w >= 250 || n < 3, `${n} ${at}`);
    }
});
test("the open bar stays under the pointer", () => {
    for (const x of [0, 300, 936, 1500, 1871]) { const i = Math.floor(x / 1872 * 185), b = bars(185, i, 1872, 2, steps)[i]; assert.ok(x >= b.x - 130 && x <= b.x + b.w + 130, `${x}: ${b.x} ${b.w}`); }
});
test("a broken cache starts afresh", () => assert.deepEqual([parse("{"), parse("[1]"), parse('{"a":1}')], [{}, {}, { a: 1 }]));
