import test from "node:test";
import assert from "node:assert/strict";
import { parse, withValue, withoutValue, isSet, defaults, serialize, isValid, SCHEMA, VERSION } from "../logic/config.mjs";

test("every default is valid", () => { for (const k in SCHEMA) assert.ok(isValid(k, SCHEMA[k].value), k); });
test("an empty file gives the defaults", () => assert.deepEqual(parse("").values, defaults()));
test("a broken file is reported, not replaced", () => {
    for (const t of ["{", "[]", "3", "null", '{"version": 99}', '{"version": "x"}']) {
        const r = parse(t);
        assert.equal(r.ok, false, t);
        assert.equal(r.problems.length, 1);
    }
});
test("one bad value does not spoil the others", () => {
    const r = parse('{"bar": {"workspaces": 7, "lowBattery": "ten"}, "accent": "red"}');
    assert.equal(r.values["bar.workspaces"], 7);
    assert.equal(r.values["bar.lowBattery"], 15);
    assert.equal(r.values.accent, "auto");
    assert.equal(r.problems.length, 2);
});
test("a scalar where a group belongs is ignored", () => assert.equal(parse('{"bar": 3}').values["bar.workspaces"], 5));
test("writing keeps unknown keys and survives a round trip", () => {
    const raw = withValue({ mine: 1, osd: { note: "x" } }, "osd.timeout", 900);
    assert.deepEqual(raw, { mine: 1, osd: { note: "x", timeout: 900 }, version: VERSION });
    assert.equal(parse(serialize(raw)).values["osd.timeout"], 900);
});
test("resetting takes out one key and keeps the rest", () => {
    const raw = { mine: 1, osd: { note: "x", timeout: 900 }, look: { scale: 90 }, version: VERSION };
    assert.deepEqual(withoutValue(raw, "osd.timeout"), { mine: 1, osd: { note: "x" }, look: { scale: 90 }, version: VERSION });
    assert.deepEqual(withoutValue(raw, "look.scale"), { mine: 1, osd: { note: "x", timeout: 900 }, version: VERSION });
    assert.deepEqual(withoutValue(raw, "bar.size"), raw);
    assert.ok(isSet(raw, "look.scale") && !isSet(raw, "bar.size"));
});
