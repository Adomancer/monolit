import test from "node:test";
import assert from "node:assert/strict";
import * as L from "../logic/layout.mjs";

const w = (o = {}) => Object.assign({ id: "a", type: "clock", style: "date", anchor: "top-left", x: 1, y: 2, w: 10, h: 4, options: {} }, o);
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
    assert.equal(p.layout.desktop[2].style, "date");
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
test("a layout nobody changed moves on, a changed one stays", () => {
    const old = [w({ type: "lyrics", style: "giant", anchor: "middle-left", x: 1, y: 0, w: 32, h: 14 }), w({ type: "music", style: "strip", anchor: "bottom-left", x: 0, y: 0, w: 10, h: 2 })];
    const read = desktop => L.parse(JSON.stringify({ version: 1, desktop })).layout.desktop;
    const bare = l => l.map(x => Object.assign({}, x, { id: "" }));
    assert.deepEqual(bare(read(old)), bare(L.preset("cards")));
    assert.deepEqual(read([...old, w()]).map(x => x.type), ["lyrics", "music", "clock"]);
});
test("a widget never grows into the whole screen", () => {
    const big = L.parse(JSON.stringify({ desktop: [w({ w: 40, h: 20 })] })).layout.desktop[0];
    assert.deepEqual([big.w, big.h], L.TYPES.clock.max);
    assert.equal(L.place(w(), 0, 0, 1900, 1000, 1920, 1080).w, L.TYPES.clock.max[0]);
});
test("a strip stays one line high", () => {
    const tall = w({ type: "music", style: "cover", w: 8, h: 8 });
    assert.equal(L.restyle(tall, "strip").h, 2);
    assert.equal(L.restyle(tall, "cover").h, 8);
    assert.equal(L.place(L.restyle(tall, "strip"), 0, 0, 320, 400, 1920, 1080).h, 2);
    assert.equal(L.clean(w({ type: "lyrics", style: "strip", w: 12, h: 6 })).h, 2);
});
test("cells follow the size of the shell", () => {
    const at = cell => L.rect(w({ x: 1, y: 1, w: 8, h: 4 }), 1920, 1080, cell);
    assert.deepEqual([at(40).w, at(60).w, at(60).x], [320, 480, 60]);
});
test("built-in layouts: no two widgets overlap", () => {
    const d = L.defaults();
    for (const [name, widgets] of [["lock", d.lock], ...L.PRESETS.map(p => [p, L.preset(p)])])
        for (const [W, H] of [[1908, 1000], [1354, 690]]) {
            const r = widgets.map(x => L.rect(x, W, H));
            r.forEach((a, i) => r.slice(i + 1).forEach(b => assert.ok(a.x + a.w <= b.x || b.x + b.w <= a.x || a.y + a.h <= b.y || b.y + b.h <= a.y, `${name} ${W} ${JSON.stringify([a, b])}`)));
        }
});
