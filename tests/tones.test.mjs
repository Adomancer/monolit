import test from "node:test";
import assert from "node:assert/strict";
import { tone, order, parse } from "../logic/tones.mjs";

test("pictures stand in the order of their colours", () => {
    const of = (...c) => ({ tone: tone(c) });
    const tones = { blue: of("#2040c0", "#101010"), red: of("#c02020", "#808080"), white: of("#f0f0f0"), green: of("#20a040"), black: of("#101010", "#1a1a1a"), yellow: of("#e0c020") };
    assert.deepEqual(order(["white", "new", "blue", "green", "black", "red", "yellow"], tones), ["red", "yellow", "green", "blue", "black", "white", "new"]);
});
test("a colourful part decides", () => {
    const [, , h] = tone(["#303030", "#404040", "#e03020"]);
    assert.ok(Math.abs(h - tone(["#e03020"])[2]) < .1);
});
test("a broken cache starts afresh", () => assert.deepEqual([parse("{"), parse("[1]"), parse('{"a":1}')], [{}, {}, { a: 1 }]));
