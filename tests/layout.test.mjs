import test from "node:test";
import assert from "node:assert/strict";
import * as L from "../logic/layout.mjs";
import * as G from "../logic/ground.mjs";

const w = (o = {}) => Object.assign({ id: "a", type: "clock", style: "giant", anchor: "top-left", x: 1, y: 2, w: 10, h: 4, options: {} }, o);
test("placing and reading back gives the same pixels", () => {
    for (const [W, H] of [[1920, 1080], [1366, 768], [2560, 1440]])
        for (const [x, y] of [[40, 80], [800, 400], [1200, 600]]) {
            const placed = L.place(w(), x, y, 400, 160, W, H), r = L.rect(placed, W, H);
            assert.ok(Math.abs(r.x - Math.min(x, W - 400)) <= 20 && Math.abs(r.y - Math.min(y, H - 160)) <= 20, `${W} ${x} ${JSON.stringify(r)}`);
        }
});
test("corner widgets stay in their corner on another screen", () => {
    const placed = L.place(w(), 1920 - 400, 1080 - 160, 400, 160, 1920, 1080);
    assert.equal(placed.anchor, "bottom-right");
    assert.deepEqual(L.rect(placed, 1366, 768), { x: 966, y: 608, w: 400, h: 160 });
});
test("nothing leaves the screen and minimum sizes hold", () => {
    const r = L.rect(w({ w: 100, h: 100, x: 90 }), 800, 600);
    assert.ok(r.x >= 0 && r.x + r.w <= 800 && r.y + r.h <= 600);
    const small = L.place(w(), 0, 0, 10, 10, 1920, 1080);
    assert.deepEqual([small.w, small.h], L.TYPES.clock.min);
});
test("reading a layout file", () => {
    assert.equal(L.parse("{ broken").ok, false);
    assert.ok(L.parse("{ broken").layout.lock.length > 0);
    assert.deepEqual(L.parse("").layout.desktop.map(x => x.type), L.defaults().desktop.map(x => x.type));
    const p = L.parse(JSON.stringify({ desktop: [w(), w(), w({ type: "nope" }), w({ x: "1" }), w({ id: "b", style: "gone" })], lock: [] }));
    assert.equal(p.dropped, 2);
    assert.equal(new Set(p.layout.desktop.map(x => x.id)).size, 3);
    assert.equal(p.layout.desktop[2].style, "giant");
    assert.deepEqual(p.layout.lock.map(x => x.type), ["password"]);
    assert.deepEqual(L.parse(L.serialize(p.layout)).layout, p.layout);
});
test("the password field cannot go missing or double up", () => {
    const pass = id => w({ id, type: "password", style: "block", w: 12, h: 2 });
    assert.deepEqual(L.settle("lock", [pass("x"), w(), pass("y")]).map(x => x.id), ["x", "a"]);
    assert.equal(L.settle("lock", []).length, 1);
    assert.equal(L.settle("desktop", [pass("x")]).length, 0);
    assert.equal(L.defaults().lock.filter(x => x.type === "password").length, 1);
});
test("presets are valid", () => {
    for (const name of L.PRESETS) for (const x of L.preset(name)) assert.deepEqual(L.clean(x), x, name);
});
test("guides", () => {
    const g = L.guides({ x: 760, y: 100, w: 400, h: 80 }, [{ x: 0, y: 100, w: 80, h: 40 }], 1920, 1080);
    assert.deepEqual(g, { x: [960], y: [100, 140] });
});
test("undo and redo", () => {
    let h = L.commit(L.commit(L.begin(1), 2), 3);
    h = L.undo(h); assert.equal(h.now, 2);
    h = L.undo(L.undo(h)); assert.equal(h.now, 1);
    h = L.redo(h); assert.equal(h.now, 2);
    h = L.commit(h, 9); assert.equal(L.redo(h).now, 9);
});
test("finding the wallpaper behind a widget", () => {
    assert.deepEqual(G.pictureSize("JPEG image data, density 72x72, baseline, precision 8, 3648x2432, components 3"), { w: 3648, h: 2432 });
    assert.deepEqual(G.pictureSize("PNG image data, 1920 x 1080, 8-bit/color RGB"), { w: 1920, h: 1080 });
    assert.equal(G.pictureSize("ASCII text"), null);
    assert.deepEqual(G.onPicture({ x: 0, y: 0, w: 1920, h: 1080 }, 1920, 1080, { w: 3840, h: 2160 }), { x: 0, y: 0, w: 3840, h: 2160 });
    assert.deepEqual(G.onPicture({ x: 0, y: 0, w: 100, h: 100 }, 1000, 500, { w: 1000, h: 700 }), { x: 0, y: 100, w: 100, h: 100 });
    assert.equal(G.isBright(.85, .9, .92), true);
    assert.equal(G.isBright(.3, .3, .5), false);
});
