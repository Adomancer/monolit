import test from "node:test";
import assert from "node:assert/strict";
import { parseLrc, parseLyricsFile, lineAt, nextChange, choose, fromEntry } from "../logic/lyrics.mjs";
import { fit, wrap } from "../logic/fit.mjs";

test("plain LRC", () => {
    const l = parseLrc("[ar:X]\n[00:12.50]two\r\n[00:01.2][00:20.00]one\n[00:30]\nno stamp");
    assert.deepEqual(l.map(x => [x.time, x.text]), [[1.2, "one"], [12.5, "two"], [20, "one"], [30, ""]]);
    assert.equal(l[0].end, 12.5);
    assert.equal(l[0].words, null);
    assert.equal(parseLrc("[offset:+500]\n[00:10.00]a")[0].time, 9.5);
});
test("word stamps", () => {
    const [l] = parseLrc("[00:10.00]<00:10.00>never <00:10.50>gonna<00:11.00>\n[00:12.00]x");
    assert.equal(l.text, "never gonna");
    assert.deepEqual(l.words, [{ text: "never", start: 10, end: 10.5 }, { text: "gonna", start: 10.5, end: 11 }]);
});
const FILE = `version: '1.0'
metadata:
  title: 'x: y'
  duration_ms: 9000
lines:
- text: It''s fine to-day
  start_ms: 1000
  end_ms: 3000
  words:
  - text: 'It''s '
    start_ms: 1000
  - text: 'fine '
    start_ms: 1500
    end_ms: 1800
  - text: to-
    start_ms: 2000
  - text: day
    start_ms: 2400
- text: "second \\"line\\""
  start_ms: 4000
  end_ms: 5000
plain: |-
  text: not a line
`;
test("LRCLIB lyricsfile", () => {
    const l = parseLyricsFile(FILE);
    assert.equal(l.length, 2);
    assert.deepEqual(l[0].words.map(w => [w.text, w.start, w.end]), [["It's", 1, 1.5], ["fine", 1.5, 1.8], ["to-day", 2, 3]]);
    assert.equal(l[1].text, 'second "line"');
    assert.equal(l[1].words, null);
});
test("current line and next change", () => {
    const l = parseLyricsFile(FILE);
    assert.deepEqual([0, 1, 3.5, 4, 99].map(t => lineAt(l, t)), [-1, 0, 0, 1, 1]);
    assert.equal(nextChange(l, 0), 1);
    assert.ok(Math.abs(nextChange(l, 1.6) - .2) < 1e-9);
    assert.equal(nextChange(l, 99), null);
    assert.equal(nextChange([], 1), null);
});
test("choosing a search result", () => {
    const r = [{ id: 1, duration: 200, syncedLyrics: "x" }, { id: 2, duration: 202, hasWordSync: true, lyricsfile: "x", syncedLyrics: "x" }, { id: 3, duration: 300, hasWordSync: true, lyricsfile: "x" }, { id: 4, duration: 200 }];
    assert.equal(choose(r, 200).id, 2);
    assert.equal(choose(r, 500), null);
    assert.equal(fromEntry({ hasWordSync: true, lyricsfile: "broken", syncedLyrics: "[00:01]a" }).length, 1);
});
test("fitting text", () => {
    assert.equal(wrap([50, 50, 50], 10, 100, 115), 2);
    const size = fit([80, 80, 80], 16, 800, 300, .8, 40, 400);
    assert.ok(wrap([80, 80, 80], 16, size, 800) * size * .8 <= 300);
    assert.ok(wrap([80, 80, 80], 16, size + 2, 800) * (size + 2) * .8 > 300);
});

test("waking a hair too early still finds the next change", () => {
    const lines = parseLrc("[00:01.00]one\n[00:03.00]two");
    const wait = nextChange(lines, 2.9995);
    assert.ok(wait > 0 && wait < 0.001);
});
