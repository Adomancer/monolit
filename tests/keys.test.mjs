import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import { rows, list, KNOWN, GROUPS } from "../logic/keys.mjs";
import en from "../i18n/en.mjs";

const bind = (modmask, key, does, more) => ({ modmask, key, keycode: 0, dispatcher: `HL.Dispatcher(${does})`, arg: "7", description: "", submap: "", non_consuming: false, ...more });
const say = (key, other) => en[key] ?? other ?? key;

test("names, and where they come from", () => {
    assert.deepEqual(rows([bind(64, "D", "exec_cmd", { description: "key.launcher" })]), [{ group: "monolit", text: "key.launcher", caps: ["SUPER", "D"] }]);
    assert.deepEqual(rows([bind(69, "t", "exec_cmd", { description: "Mail" })]), [{ group: "own", text: "Mail", caps: ["SUPER", "CTRL", "SHIFT", "T"] }]);
    assert.equal(rows([bind(64, "F", "exec_cmd")])[0].text, "does.command");
    assert.equal(rows([bind(64, "P", "pin")])[0].text, "pin");
    assert.equal(rows([{ ...bind(64, "P", ""), dispatcher: "exec", arg: "kitty" }])[0].text, "exec kitty");
});
test("ten workspaces and four directions are one row each", () => {
    const digits = [..."1234567890"].flatMap(k => [bind(64, k, "focus"), bind(65, k, "move")]), arrows = ["Left", "Right", "Up", "Down"].map(k => bind(64, k, "focus"));
    assert.deepEqual(rows([...digits, ...arrows]).map(r => [r.text, ...r.caps]), [["does.focus.workspace", "SUPER", "digits"], ["does.move.workspace", "SUPER", "SHIFT", "digits"], ["does.focus", "SUPER", "arrows"]]);
    assert.deepEqual(rows([bind(64, "3", "exec_cmd", { description: "Third" })])[0].caps, ["SUPER", "3"]);
});
test("special keys read like words, and have their place", () => assert.deepEqual(rows([bind(0, "XF86AudioRaiseVolume", "exec_cmd", { description: "key.volumeUp" })]), [{ group: "hardware", text: "key.volumeUp", caps: ["Audio Raise Volume"] }]));
test("what only works in a submap, or passes the key on, is left out", () => assert.deepEqual(rows([bind(0, "x", "close", { submap: "resize" }), bind(0, "Caps_Lock", "exec_cmd", { non_consuming: true })]), []));
test("searching by name or by key", () => {
    const all = rows([bind(64, "D", "exec_cmd", { description: "key.launcher" }), bind(65, "F", "float"), bind(64, "Q", "close")]), names = q => list(all, q, say).filter(r => r.name).map(r => r.name);
    assert.deepEqual(list(all, "", say).map(r => r.heading ?? r.name), ["Monolit", "Launcher", "Windows and workspaces", "Float the window", "Close the window"]);
    assert.deepEqual(names("close"), ["Close the window"]);
    assert.deepEqual(names("super+shift"), ["Float the window"]);
    assert.deepEqual(names("super d"), ["Launcher"]);
    assert.deepEqual(list(all, "zzz", say), []);
});
test("everything Monolit binds has a name", () => {
    const read = f => fs.readFileSync(new URL(`../${f}`, import.meta.url), "utf8"), lua = read("hypr/monolit.lua");
    for (const [, k] of (lua + read("install.sh")).matchAll(/"(key\.\w+)"/g)) assert.ok(k in en, k);
    for (const [, p] of lua.matchAll(/\{ "[^"]+ \+ [^"]+", "(\w+)" \}/g)) assert.ok(`key.${p}` in en, p);
    for (const k of [...KNOWN.map(d => `does.${d}`), "does.command", "does.focus.workspace", "does.move.workspace", ...GROUPS.map(g => `keys.${g}`)]) assert.ok(k in en, k);
});
