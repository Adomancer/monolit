import test from "node:test";
import assert from "node:assert/strict";
import * as U from "../logic/usage.mjs";

const at = (h, m, s = 0, d = 1) => new Date(2027, 0, d, h, m, s).getTime();
test("time is split at the hour and at midnight", () => {
    let data = U.add(U.empty(), "kitty", at(9, 50), at(10, 20));
    assert.deepEqual([data.days["2027-01-01"].hours[9], data.days["2027-01-01"].hours[10]], [600, 1200]);
    data = U.add(data, "kitty", at(23, 59, 30), at(0, 0, 30, 2));
    assert.deepEqual([U.day(data, "2027-01-01").total, U.day(data, "2027-01-02").total], [1830, 30]);
    assert.equal(U.add(data, "", 0, 9), data);
    assert.equal(U.add(data, "kitty", 9, 9), data);
});
test("a day with imported time, and importing twice", () => {
    const own = U.add(U.empty(), "kitty", at(9, 0), at(9, 10)), other = { "2027-01-01": { apps: { kitty: 300, code: 900 }, hours: [0, 60] } };
    const data = U.withImport(U.withImport(own, other), other), d = U.day(data, "2027-01-01");
    assert.equal(d.total, 1800);
    assert.deepEqual(d.apps.map(a => a.id), ["code", "kitty"]);
    assert.equal(d.hours[1], 60);
});
test("the week and its average skip empty days", () => {
    const data = U.add(U.empty(), "a", at(1, 0), at(2, 0)), week = U.week(data, "2027-01-03");
    assert.deepEqual(week.map(d => d.key), ["2026-12-28", "2026-12-29", "2026-12-30", "2026-12-31", "2027-01-01", "2027-01-02", "2027-01-03"]);
    assert.equal(U.average(week), 3600);
    assert.equal(U.average([]), 0);
});
test("limits are told once a day", () => {
    let data = U.withLimit(U.add(U.empty(), "game", at(9, 0), at(9, 30)), "game", 30);
    assert.equal(U.due(data, "game", "2027-01-01"), 30);
    data = U.markTold(data, "game", "2027-01-01");
    assert.equal(U.due(data, "game", "2027-01-01"), 0);
    assert.equal(U.due(U.withLimit(data, "game", 0), "game", "2027-01-01"), 0);
    assert.equal(U.due(data, "other", "2027-01-01"), 0);
});
test("the file", () => {
    assert.equal(U.parse("{ broken"), null);
    assert.equal(U.parse('{"version": 9}'), null);
    assert.deepEqual(U.parse(""), U.empty());
    const data = U.withLimit(U.add(U.empty(), "a", at(1, 0), at(1, 5)), "a", 60);
    assert.deepEqual(U.parse(U.serialize(data)), data);
    assert.deepEqual(U.parse('{"days": {"x": {}, "2027-01-01": {"apps": {"a": -5, "b": 7}}}}').days["2027-01-01"].apps, { b: 7 });
});
test("durations in words", () => {
    const w = { h: "h", m: "m" };
    assert.deepEqual([0, 59, 60, 3600, 12000].map(s => U.span(s, w)), ["0m", "0m", "1m", "1h", "3h 20m"]);
});
