import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import { weeks } from "../logic/calendar.mjs";
import { clock, ago } from "../logic/time.mjs";
import { describe } from "../logic/weather.mjs";
import { sorted } from "../logic/networks.mjs";
import { plain } from "../logic/text.mjs";
import en from "../i18n/en.mjs";

test("a month starts on the right weekday", () => {
    const jan = weeks(2027, 0); // 1 January 2027 is a Friday
    assert.equal(jan.length, 42);
    assert.deepEqual(jan.slice(3, 6).map(c => [c.day, c.inMonth]), [[31, false], [1, true], [2, true]]);
    assert.equal(weeks(2028, 1).filter(c => c.inMonth).length, 29);
    assert.equal(weeks(2027, 1)[0].inMonth, true); // 1 February 2027 is a Monday
});
test("notification markup", () => {
    assert.equal(plain('a <b>bold</b> <a href="x">link</a> &amp; 1 < 2<br/>end'), "a bold link & 1 < 2\nend");
    assert.equal(plain("&amp;lt;"), "&lt;");
    assert.equal(plain("<binary> x <5"), "<binary> x <5");
});
test("durations", () => {
    assert.equal(clock(65), "1:05");
    assert.equal(clock(3605), "1:00:05");
    assert.equal(clock(NaN), "0:00");
    assert.deepEqual([ago(1000), ago(120000), ago(7200000), ago(2 * 864e5)], [["time.now"], ["time.minutes", 2], ["time.hours", 2], ["time.days", 2]]);
});
test("every weather code has a text and an icon", () => {
    const icons = fs.readFileSync(new URL("../theme/Icons.qml", import.meta.url), "utf8");
    for (let c = 0; c < 100; c++) {
        const d = describe(c);
        assert.ok(en[d.text], d.text);
        assert.match(icons, new RegExp(`string ${d.icon}:`));
    }
});
test("the connected network comes first, then known, then strong", () => {
    const n = (name, connected, known, signal) => ({ name, connected, known, signal });
    assert.deepEqual(sorted([n("weak", false, false, .2), n("strong", false, false, .9), n("known", false, true, .1), n("here", true, true, .5), n("", false, false, 1)]).map(x => x.name),
        ["here", "known", "strong", "weak"]);
});
test("every key used in QML is translated", () => {
    const root = new URL("..", import.meta.url).pathname;
    for (const dir of ["services", "surfaces", "components", "widgets"])
        for (const f of fs.readdirSync(root + dir, { recursive: true })) if (f.endsWith(".qml"))
            for (const m of fs.readFileSync(`${root}${dir}/${f}`, "utf8").matchAll(/I18n\.t\((?:[^)"]*\? )?"([\w.]+)"(?: : "([\w.]+)")?/g))
                for (const k of [m[1], m[2]].filter(Boolean)) assert.ok(k in en, `${f}: ${k}`);
});
test("every icon named in QML exists", () => {
    const root = new URL("..", import.meta.url).pathname, icons = fs.readFileSync(`${root}theme/Icons.qml`, "utf8");
    for (const dir of ["surfaces", "components"])
        for (const f of fs.readdirSync(root + dir, { recursive: true })) if (f.endsWith(".qml"))
            for (const line of fs.readFileSync(`${root}${dir}/${f}`, "utf8").split("\n"))
                for (const part of line.matchAll(/\bicon: (?!string)([^;}]*)/g))
                    for (const m of part[1].matchAll(/(?:^|[?:] )"(\w+)"/g)) assert.match(icons, new RegExp(`string ${m[1]}:`), `${f}: ${m[1]}`);
    const launcher = fs.readFileSync(`${root}surfaces/launcher/Launcher.qml`, "utf8");
    for (const m of launcher.matchAll(/(?:panel|action)\("\w+", "[\w.]+", "(\w+)"/g)) assert.match(icons, new RegExp(`string ${m[1]}:`), m[1]);
});
test("every widget, style and preset has a name", async () => {
    const { TYPES, PRESETS } = await import("../logic/layout.mjs");
    const keys = [...Object.keys(TYPES).map(t => `widget.${t}`), ...Object.values(TYPES).flatMap(t => t.styles.map(s => `style.${s}`)), ...PRESETS.map(p => `preset.${p}`)];
    for (const k of keys) assert.ok(k in en, k);
});
