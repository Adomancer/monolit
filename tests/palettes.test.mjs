import test from "node:test";
import assert from "node:assert/strict";
import { DARK, LIGHT, look, tinted, deepen, isLight } from "../logic/palettes.mjs";
import { contrast } from "../logic/accent.mjs";
import { SCHEMA } from "../logic/config.mjs";
import { files, nearest } from "../logic/appcolors.mjs";

const accents = ["#ff6b4a", "#ffb02e", "#9bd34a", "#3fc9a6", "#4aa8ff", "#a58bff", "#ff7ab8", "#ffffff", "#808080"];
test("every palette has a light and a dark side", () => {
    assert.deepEqual([...Object.keys(DARK), "wallpaper"], SCHEMA["look.palette"].of);
    assert.deepEqual(Object.keys(LIGHT), Object.keys(DARK));
});
test("everything can be read", () => {
    for (const name of SCHEMA["look.palette"].of) for (const light of [false, true]) for (const accent of accents) {
        const c = look(name, light, accent), says = `${name} ${light} ${accent}`;
        for (const ground of [c.ink, c.raised, c.high]) {
            assert.ok(contrast(c.paper, ground) >= 10, `paper ${says} ${ground}`);
            assert.ok(contrast(c.muted, ground) >= 4, `muted ${says} ${ground} ${contrast(c.muted, ground)}`);
        }
        if (accent !== "#808080") assert.ok(contrast(c.accent, c.ink) >= 4.5, `accent ${says} ${contrast(c.accent, c.ink)}`);
        assert.ok(contrast(c.danger, c.ink) >= 4.5, `danger ${says}`);
    }
});
test("the accent keeps its hue and a dark one is left alone", () => {
    assert.equal(deepen("#202060"), "#202060");
    assert.equal(tinted("#ff6b4a", false).length, 4);
    assert.equal(look("nothing", false, "#ff6b4a").ink, DARK.midnight[0]);
});
test("light by choice or by day", () => {
    assert.deepEqual([["dark", false], ["light", true], ["auto", false], ["auto", true]].map(a => isLight(...a)), [false, true, true, false]);
});
test("files for other programs, in both modes", () => {
    const side = light => { const c = look("ocean", light, "#ffb02e"); return Object.assign({ inkRaised: c.raised }, c); };
    for (const light of [false, true]) {
        const f = files(side(light), side(!light));
        assert.ok(!/undefined|NaN/.test(Object.values(f).join("")));
        assert.equal(f.desktop.split(" ")[0], light ? "light" : "dark");
        assert.match(f["gtk4.css"], /prefers-color-scheme: light[^]*--window-bg-color: #ecf4fa/); assert.match(f["gtk4.css"], /prefers-color-scheme: dark[^]*--window-bg-color: #08111a/);
        for (const row of f["qt.conf"].trim().split("\n").slice(1)) assert.match(row, /^\w+_colors=(#ff[0-9a-f]{6}, ){20}#ff[0-9a-f]{6}$/);
        for (const m of f["kitty.conf"].matchAll(/^color(?:[1-6]|9|1[0-5]) (#\w+)$/gm)) assert.ok(contrast(m[1], side(light).ink) >= 4.4, m[0]);
    }
    assert.deepEqual(["#ff6b4a", "#ffb02e", "#3fc9a6", "#4aa8ff", "#a58bff", "#ff7ab8", "#808890"].map(nearest), ["orange", "yellow", "teal", "blue", "purple", "pink", "slate"]);
});
