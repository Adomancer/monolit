import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import { batteryIcon, wifiIcon, volumeIcon } from "../logic/status.mjs";
import en from "../i18n/en.mjs";
import id from "../i18n/id.mjs";

test("charging hides the warning", () => {
    assert.equal(batteryIcon(5, true, 15), "batteryCharging");
    assert.equal(batteryIcon(15, false, 15), "batteryWarning");
    assert.equal(batteryIcon(16, false, 15), "batteryLow");
});
test("every icon name exists in the theme", () => {
    const theme = fs.readFileSync(new URL("../theme/Icons.qml", import.meta.url), "utf8");
    const names = new Set();
    for (let p = 0; p <= 100; p++) {
        names.add(batteryIcon(p, false, 15)).add(batteryIcon(p, true, 15)).add(wifiIcon(p / 100)).add(volumeIcon(p, false)).add(volumeIcon(p, true));
    }
    for (const n of names) assert.match(theme, new RegExp(`string ${n}:`), n);
});
test("both languages have the same keys", () => assert.deepEqual(Object.keys(id).sort(), Object.keys(en).sort()));
