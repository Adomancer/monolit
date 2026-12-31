import test from "node:test";
import assert from "node:assert/strict";
import * as D from "../logic/displays.mjs";

const raw = { name: "eDP-1", description: "Panel", width: 1920, height: 1080, refreshRate: 144.149, x: 0, y: 0, scale: 1, transform: 0, availableModes: ["1920x1080@144.15Hz", "1920x1080@60.20Hz", "1280x720@60.00Hz"] };
const [m] = D.read([raw]);
test("reading a monitor", () => {
    assert.deepEqual(m.now, { w: 1920, h: 1080, hz: 144.15, scale: 1, turn: 0, place: "0x0" });
    assert.deepEqual(D.sizes(m.modes), [{ w: 1920, h: 1080 }, { w: 1280, h: 720 }]);
    assert.deepEqual(D.rates(m.modes, 1920, 1080), [144.15, 60.2]);
    assert.equal(D.read([{ name: "H", width: 800, height: 600, refreshRate: 60, scale: 1, x: 0, y: 0 }])[0].modes.length, 1);
    assert.deepEqual(D.read(null), []);
});
test("only scales that leave whole pixels", () => {
    for (const [w, h] of [[1920, 1080], [2560, 1440], [3840, 2160], [1366, 768], [2880, 1800]])
        for (const s of D.scales(w, h)) assert.ok(Math.abs(w / s - Math.round(w / s)) < 1e-6 && Math.abs(h / s - Math.round(h / s)) < 1e-6 && h / s >= 600, `${w} ${s}`);
    assert.ok([1, 1.2, 1.25, 1.5].every(s => D.scales(1920, 1080).includes(s)));
    assert.ok(!D.scales(1920, 1080).includes(2));
    assert.ok(D.scales(3840, 2160).includes(2));
});
test("a new resolution takes the nearest rate and scale", () => {
    const d = D.resize(Object.assign({}, m.now, { scale: 1.5 }), m.modes, 1280, 720);
    assert.equal(d.hz, 60);
    assert.ok(D.scales(1280, 720).includes(d.scale));
    assert.deepEqual(D.logical({ w: 1920, h: 1080, scale: 1.25, turn: 1 }), [864, 1536]);
});
test("the Lua that is sent", () => {
    assert.equal(D.lua("eDP-1", Object.assign({}, m.now, { scale: 4 / 3, place: "auto" })), 'hl.monitor({ output = "eDP-1", mode = "1920x1080@144.15", position = "auto", scale = 1.333333, transform = 0 })');
    assert.equal(D.lua('x" })os.execute("', m.now), "");
    assert.equal(D.lua("eDP-1", Object.assign({}, m.now, { place: '0x0" }' })), "");
});
test("the file", () => {
    const all = { "eDP-1": m.now };
    assert.deepEqual(D.parse(D.serialize(all)), all);
    assert.deepEqual(D.parse('{"monitors": {"a b": {}, "DP-1": {"w": 0}}}'), {});
    assert.deepEqual(D.parse("{ broken"), {});
});
