import test from "node:test";
import assert from "node:assert/strict";
import { parse, format, place, nudge, PARTS } from "../logic/barlayout.mjs";

const start = "workspaces | title | tray status clock";
test("a layout is read and written", () => {
    assert.deepEqual(parse(start), { left: ["workspaces"], centre: ["title"], right: ["tray", "status", "clock"], off: ["launcher", "volume", "power"] });
    assert.equal(format(parse(start)), start);
    assert.deepEqual(parse("||").off, PARTS);
});
test("anything else is refused", () => { for (const bad of ["", "clock", "a | b | c", "clock | clock | ", "clock | | | tray"]) assert.equal(parse(bad), null, bad); });
test("moving a part", () => {
    assert.equal(place(start, "clock", "left", 0), "clock workspaces | title | tray status");
    assert.equal(place(start, "power", "right", 9), "workspaces | title | tray status clock power");
    assert.equal(place(start, "title", "off", 0), "workspaces |  | tray status clock");
    assert.equal(place(start, "nothing", "left", 0), start);
});
test("arrow keys", () => {
    assert.equal(nudge(start, "status", 0, -1), "workspaces | title | status tray clock");
    assert.equal(nudge(start, "workspaces", -1, 0), start);
    assert.equal(nudge(start, "workspaces", 1, 0), " | workspaces title | tray status clock");
    assert.equal(parse(nudge(start, "clock", 1, 0)).off.includes("clock"), true);
});
