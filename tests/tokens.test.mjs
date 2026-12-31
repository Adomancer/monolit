import test from "node:test";
import fs from "node:fs";
import assert from "node:assert/strict";
import { check, checkRepo } from "../tools/check-tokens.mjs";

test("the checker catches literals", () => {
    for (const bad of ['color: "#fff"', "duration: 200", "font.pixelSize: 14", "radius: 4", "leftMargin: 8", "spacing: 2", "loops: Animation.Infinite"])
        assert.equal(check(bad).length, 1, bad);
    for (const good of ["duration: Motion.enter", "spacing: Metrics.gap", "radius: 0", "spacing: 0", 'color: "transparent"'])
        assert.equal(check(good).length, 0, good);
});
test("logic uses only what Qt's JavaScript engine knows", () => {
    const dir = new URL("../logic/", import.meta.url);
    for (const f of fs.readdirSync(dir)) {
        const code = fs.readFileSync(new URL(f, dir), "utf8").replace(/\/\/.*/g, "");
        assert.doesNotMatch(code, /\.(flatMap|flat|matchAll|replaceAll|at|findLast|toSorted)\(|Object\.(fromEntries|hasOwn)|(\?\?|\|\||&&)=/, f);
        // In a module, QML forgets the assignment in `x => x.y = f()`; `x => { x.y = f(); }` works.
        assert.doesNotMatch(code, /=> *[\w.]+(\[.*?\])? *[-+*\/]?= *[^=>]/, f);
    }
});
test("no design literal outside theme/", () => assert.deepEqual(checkRepo(), []));
