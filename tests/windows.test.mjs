import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import { KEYS, options, border, blur, settingsWindow } from "../logic/windows.mjs";
import { SCHEMA } from "../logic/config.mjs";

test("every window option reaches Hyprland", () => assert.deepEqual([...KEYS].sort(), Object.keys(SCHEMA).filter(k => k.startsWith("windows.")).sort()));
test("options become Lua", () => {
    assert.equal(options({ "windows.gapsIn": 4, "windows.inactive": 85 }, ["windows.gapsIn", "windows.inactive"]), "hl.config({ general = { gaps_in = 4 } }) hl.config({ decoration = { inactive_opacity = 0.85 } })");
    assert.equal(options({}, []), "");
    assert.match(border("#ff6b4a", "#181823"), /active_border = "rgb\(ff6b4a\)"/);
    assert.match(blur(false), /blur = false/);
});
test("the settings window keeps one rule, whatever its corners", () => {
    const start = fs.readFileSync(new URL("../hypr/monolit.lua", import.meta.url), "utf8");
    assert.ok(start.includes(settingsWindow(32)));
    assert.match(settingsWindow(0), /rounding = 0 /);
});
