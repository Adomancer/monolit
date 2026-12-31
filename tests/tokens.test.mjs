import test from "node:test";
import assert from "node:assert/strict";
import { check, checkRepo } from "../tools/check-tokens.mjs";

test("the checker catches literals", () => {
    for (const bad of ['color: "#fff"', "duration: 200", "font.pixelSize: 14", "radius: 4", "leftMargin: 8", "spacing: 2", "loops: Animation.Infinite"])
        assert.equal(check(bad).length, 1, bad);
    for (const good of ["duration: Motion.enter", "spacing: Metrics.gap", "radius: 0", "spacing: 0", 'color: "transparent"'])
        assert.equal(check(good).length, 0, good);
});
test("no design literal outside theme/", () => assert.deepEqual(checkRepo(), []));
