import test from "node:test";
import assert from "node:assert/strict";
import { level, next } from "../logic/battery.mjs";

// Feeds readings [onBattery, percent] in order and lists what was warned about.
const run = (readings, low = 15) => {
    let told = 0;
    return readings.map(([on, percent]) => { const r = next(told, on, level(on, percent, low)); told = r.told; return r.warn; });
};
test("warns once when low and once when almost empty", () => assert.deepEqual(run([[true, 16], [true, 15], [true, 14], [true, 5], [true, 4]]), [0, 1, 0, 2, 0]));
test("a wavering reading does not repeat it", () => assert.deepEqual(run([[true, 15], [true, 16], [true, 15]]), [1, 0, 0]));
test("the charger starts over", () => assert.deepEqual(run([[true, 15], [false, 15], [true, 15]]), [1, 0, 1]));
test("plugged in is fine, even at 0", () => assert.deepEqual(run([[false, 0], [false, 3]]), [0, 0]));
test("starting almost empty skips the first warning", () => assert.deepEqual(run([[true, 3], [true, 3]]), [2, 0]));
test("the limit can be as low as the last warning", () => assert.deepEqual(run([[true, 6], [true, 5]], 5), [0, 2]));
