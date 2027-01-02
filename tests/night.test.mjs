import test from "node:test";
import assert from "node:assert/strict";
import { inside, isOn, key, lastEdge, parse } from "../logic/night.mjs";

const plan = { schedule: true, from: 18 * 60, to: 6 * 60 }, never = { on: false, at: 0, key: "" };
const at = (day, h, m = 0) => new Date(2027, 0, day, h, m);
const hand = (on, when, p = plan) => ({ on, at: when.getTime(), key: key(p) });

test("over midnight, within a day, and the same time twice", () => {
    assert.deepEqual([1079, 1080, 1439, 0, 359, 360].map(m => inside(m, 1080, 360)), [false, true, true, true, true, false]);
    assert.deepEqual([59, 60, 119, 120].map(m => inside(m, 60, 120)), [false, true, true, false]);
    assert.equal(inside(60, 60, 60), false);
});
test("the last turn", () => {
    assert.equal(lastEdge(at(2, 20), plan), at(2, 18).getTime());
    assert.equal(lastEdge(at(2, 18), plan), at(2, 18).getTime());
    assert.equal(lastEdge(at(2, 3), plan), at(1, 18).getTime());
    assert.equal(lastEdge(at(1, 12), plan), at(1, 6).getTime());
});
test("the schedule turns it on and off", () => assert.deepEqual([at(2, 17, 59), at(2, 18), at(3, 5, 59), at(3, 6)].map(t => isOn(t, never, plan)), [false, true, true, false]));
test("a choice by hand holds until the next turn", () => {
    assert.deepEqual([at(2, 21), at(3, 5), at(3, 7), at(3, 18)].map(t => isOn(t, hand(false, at(2, 20)), plan)), [false, false, false, true]);
    assert.deepEqual([at(2, 13), at(2, 19), at(3, 7)].map(t => isOn(t, hand(true, at(2, 12)), plan)), [true, true, false]);
});
test("another schedule starts afresh", () => assert.equal(isOn(at(2, 21), hand(false, at(2, 20)), { ...plan, from: 19 * 60 }), true));
test("without a schedule only the hand counts", () => {
    const off = { ...plan, schedule: false };
    assert.equal(isOn(at(5, 12), hand(true, at(2, 20), off), off), true);
    assert.equal(isOn(at(5, 23), never, off), false);
});
test("a broken or missing file is off", () => { for (const t of ["", "{", "null", '{"on": 1}']) assert.deepEqual(parse(t), never); });
