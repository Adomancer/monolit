import test from "node:test";
import assert from "node:assert/strict";
import { GROUPS, HIDDEN, CLOCKS, items, find, shown, at, stepped } from "../logic/settings.mjs";
import { SCHEMA, PLACES } from "../logic/config.mjs";
import { area, windowAt, fileName, editedName } from "../logic/capture.mjs";
import { files, mix } from "../logic/appcolors.mjs";
import { contrast } from "../logic/accent.mjs";
import { PARTS, SECTIONS } from "../logic/barlayout.mjs";
import en from "../i18n/en.mjs";
import id from "../i18n/id.mjs";

const own = { "look.palette": "palette", accent: "accent", "bar.layout": "bar", "clock.format": "clock", "notifications.position": "place", "osd.position": "place" };
test("every option can be changed in the settings window", () => {
    const listed = GROUPS.flatMap(g => items(g).map(i => i.key));
    assert.deepEqual([...listed, ...HIDDEN].sort(), Object.keys(SCHEMA).sort());
    for (const g of GROUPS) {
        assert.ok(`settings.${g.id}` in en, g.id);
        for (const s of g.sections) assert.ok(`head.${s.id}` in en, s.id);
        for (const i of items(g)) {
            assert.ok(`set.${i.key}` in en, i.key);
            const kind = own[i.key] ?? { boolean: "toggle", number: "number", string: SCHEMA[i.key].of ? "choice" : "text" }[typeof SCHEMA[i.key].value];
            assert.equal(i.kind, kind, i.key);
            if (kind === "choice") for (const c of i.of) assert.ok(`choice.${c}` in en, c);
            if (i.unit) assert.ok(`unit.${i.unit}` in en, i.unit);
        }
    }
    for (const k of [...PLACES.map(p => `place.${p}`), ...PARTS.map(p => `part.${p}`), ...SECTIONS.map(p => `section.${p}`), ...SCHEMA["look.palette"].of.map(p => `palette.${p}`)]) assert.ok(k in en, k);
    assert.ok(CLOCKS.includes(SCHEMA["clock.format"].value));
});
test("finding an option", () => {
    const keys = q => find(q, k => en[k]).flatMap(g => g.items.map(i => i.key));
    assert.deepEqual(keys("round corners"), ["windows.rounding"]);
    assert.ok(keys("battery").includes("bar.lowBattery"));
    assert.ok(keys("launcher").includes("terminal"));
    assert.deepEqual(keys("zzzz"), []);
});
test("sliders", () => {
    const idle = items(GROUPS.find(g => g.id === "idle"))[0];
    assert.deepEqual(shown(idle, 0), ["osd.off"]);
    assert.deepEqual(shown(idle, 600), ["unit.seconds", 10]);
    assert.equal(at(idle, 1), 3600);
    assert.deepEqual(shown({ key: "night.from", unit: "clock" }, 65), ["unit.clock", "01:05"]);
    assert.equal(at({ min: 75, max: 150, step: 5 }, 0), 75);
    assert.equal(at({ min: 75, max: 150, step: 5 }, .5), 115);
});
test("both languages have the same texts", () => assert.deepEqual(Object.keys(en).sort(), Object.keys(id).sort()));
test("stepping numbers", () => {
    assert.equal(stepped(5, 1, 5, 1, 20), 10);
    assert.equal(stepped(7, 1, 5, 1, 20), 10);
    assert.equal(stepped(7, -1, 5, 1, 20), 5);
    assert.equal(stepped(5, -1, 5, 1, 20), 1);
    assert.equal(stepped(20, 1, 5, 1, 20), 20);
});
test("choosing an area or a window", () => {
    assert.deepEqual(area(100, 80, 20.5, 10, 1920, 1080), { x: 20, y: 10, w: 80, h: 70 });
    assert.deepEqual(area(1900, 1000, 2500, 2000, 1920, 1080), { x: 1900, y: 1000, w: 20, h: 80 });
    assert.equal(area(5, 5, 7, 200, 1920, 1080), null);
    const w = [{ n: 1, x: 0, y: 0, w: 500, h: 500, floating: false, focus: 0 }, { n: 2, x: 100, y: 100, w: 50, h: 50, floating: true, focus: 1 }];
    assert.equal(windowAt(w, 120, 120).n, 2);
    assert.equal(windowAt(w, 20, 20).n, 1);
    assert.equal(windowAt(w, 900, 20), null);
    assert.deepEqual(["/a.b/c.png", "/a.b/c-edited.png", "/a.b/c"].map(editedName), ["/a.b/c-edited.png", "/a.b/c-edited.png", "/a.b/c-edited"]);
    assert.equal(fileName(new Date(2027, 0, 2, 3, 4, 5), "png"), "2027-01-02_03-04-05.png");
});
test("colours for other apps stay readable", () => {
    assert.equal(mix("#000000", "#ffffff", .5), "#808080");
    const c = { ink: "#0b0b12", inkRaised: "#181823", paper: "#f4f1f3", muted: "#8d8a9b", accent: "#ff6b4a" };
    for (const accent of ["#ff6b4a", "#44b3d6", "#77ddaa", "#ffffff"]) {
        const f = files({ ...c, accent, danger: "#ff4d4d", light: false }, { ...c, accent, danger: "#ff4d4d", light: true });
        assert.ok(!/undefined|NaN/.test(Object.values(f).join("")));
        for (const m of f["kitty.conf"].matchAll(/^color(?:[1-6]|9|1[0-4]) (#\w+)$/gm)) assert.ok(contrast(m[1], c.ink) >= 4.5, m[0]);
    }
});
