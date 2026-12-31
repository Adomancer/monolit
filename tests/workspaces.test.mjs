import test from "node:test";
import assert from "node:assert/strict";
import { cells, step, windowTitle } from "../logic/workspaces.mjs";

test("the base workspaces are always there", () =>
    assert.deepEqual(cells([], 1, 5).map(c => `${c.id}:${c.state}`), ["1:active", "2:empty", "3:empty", "4:empty", "5:empty"]));
test("higher workspaces appear only while used or active", () => {
    const open = [{ id: 8, windows: 1 }, { id: 7, windows: 0 }, { id: -98, windows: 2 }];
    assert.deepEqual(cells(open, 6, 2).map(c => c.id), [1, 2, 6, 8]);
});
test("active wins over urgent, urgent over used", () => {
    const open = [{ id: 1, windows: 1, urgent: true }, { id: 2, windows: 1, urgent: true }, { id: 3, windows: 1 }];
    assert.deepEqual(cells(open, 1, 3).map(c => c.state), ["active", "urgent", "used"]);
});
test("scrolling stops at the ends", () => {
    const list = cells([], 1, 3);
    assert.equal(step(list, 1, -1), 1);
    assert.equal(step(list, 1, 1), 2);
    assert.equal(step(list, 3, 1), 3);
    assert.equal(step(list, 9, 1), 9);
});
test("the app name is not repeated", () => {
    assert.equal(windowTitle("Firefox", "News — Mozilla Firefox"), "News — Mozilla Firefox");
    assert.equal(windowTitle("kitty", "~/project"), "kitty, ~/project");
    assert.equal(windowTitle("kitty", ""), "kitty");
    assert.equal(windowTitle("", ""), "");
});
