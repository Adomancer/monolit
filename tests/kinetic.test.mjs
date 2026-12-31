import test from "node:test";
import assert from "node:assert/strict";
import * as K from "../logic/kinetic.mjs";

const near = (a, b, by = 1e-6) => assert.ok(Math.abs(a - b) <= by, `${a} is not ${b}`);
const words = text => text.split(" ").map((t, i, all) => ({ time: i * .5, end: i * .5 + .5, text: t + (i < all.length - 1 ? " " : "") }));

test("word timing is kept, and without it the words follow each other quickly", () => {
    const w = words("hey you");
    assert.deepEqual(K.pieces({ time: 0, text: "hey you", words: w }), w);
    const p = K.pieces({ time: 10, text: "satu dua tiga" });
    assert.deepEqual(p.map(x => x.text), ["satu ", "dua ", "tiga"]);
    near(p[2].time, 10 + 2 * K.STEP);
    assert.equal(K.pieces(null)[0].text, "♪");
    assert.deepEqual(K.pieces({ time: 0, text: "君の名前は" }).map(x => x.text), ["君の", "名前", "は"]);
});
test("a spring arrives, and the frame rate does not change its path", () => {
    let a = { x: 0, v: 0 }, b = { x: 0, v: 0 };
    for (let i = 0; i < 30; i++) a = K.spring(a, 1, 1 / 60, 20, .7);
    for (let i = 0; i < 72; i++) b = K.spring(b, 1, 1 / 144, 20, .7);
    near(a.x, b.x, .002);
    for (let i = 0; i < 200; i++) a = K.spring(a, 1, 1 / 60, 20, .7);
    assert.deepEqual(a, { x: 1, v: 0 });
});
test("pieces of a word are one block, filled in the rhythm of its pieces", () => {
    const u = K.units([{ time: 0, end: 1, text: "good" }, { time: 1, end: 3, text: "bye " }, { time: 3, end: 4, text: "now" }]);
    assert.deepEqual(u.map(x => x.text), ["goodbye", "now"]);
    near(K.progress(u[0], 1), 4 / 7);
    near(K.progress(u[0], 9), 1);
    assert.equal(K.push(u[1], 2.9), 0);
    assert.ok(K.push(u[0], 2) > K.push(u[0], .1));
    assert.deepEqual(K.units(K.pieces({ time: 0, text: "君の名前は" })).map(x => x.text), ["君の名前", "は"]);
});
test("a wall fills its width and height whatever is pushing, and no text is squeezed out", () => {
    for (const text of ["Hey", "I want it that way", "word ".repeat(28).trim(), "supercalifragilisticexpialidocious now"]) {
        const u = K.units(words(text)), widths = u.map(x => x.text.length * .5), W = 860, H = 300, gap = 12;
        const p = K.plan(widths, W, H, gap, 124);
        assert.ok(p.tall <= H + .01, text);
        for (let on = -1; on < u.length; on++) {
            const cells = K.flex(p, widths, u.map((_, i) => i === on ? 1 : 0), W, gap);
            p.rows.forEach(r => near(cells[r.to - 1].x + cells[r.to - 1].w, W, .01));
            near(cells[u.length - 1].y + cells[u.length - 1].h, p.tall, .01);
            cells.forEach((c, i) => assert.ok(c.w >= widths[i] * p.size && c.h > p.size * .9, `${text}: ${i}`));
            if (on >= 0 && u.length > 4) assert.ok(cells[on].w > K.flex(p, widths, u.map(() => 0), W, gap)[on].w);
        }
    }
    assert.deepEqual(K.plan([], 100, 100, 4, 50).rows, []);
});
test("phrases keep every word, stay short and never overlap", () => {
    const p = K.phrases(words("I want to run away tonight"));
    assert.equal(p.map(x => x.text).join(" "), "I want to run away tonight");
    p.forEach((x, i) => { assert.ok(x.text.length <= 14); if (i) assert.ok(p[i - 1].end <= x.show + 1e-9); });
    near(p[0].show, -K.EARLY);
});
test("the pile always fills its height", () => {
    for (const p of [0, .2, .5, .97, 1]) near([-3, -2, -1, 0, 1].reduce((s, i) => s + K.share(i - p), 0), 1);
    assert.equal(K.share(1), 0);
});
