import test from "node:test";
import fs from "node:fs";
import assert from "node:assert/strict";
import * as Logo from "../logic/logo.mjs";

const paths = f => [...fs.readFileSync(new URL(`../assets/logo/${f}.svg`, import.meta.url), "utf8").matchAll(/ d="([^"]+)"/g)].map(m => m[1]);
test("the shell draws the same logo as the files", () => {
    for (const f of ["symbol", "symbol-dark", "icon"]) assert.deepEqual(paths(f), [Logo.BLOCK, Logo.STONE], f);
    for (const f of ["lockup", "lockup-dark"]) assert.deepEqual(paths(f), [Logo.BLOCK, Logo.STONE, Logo.NAME], f);
});
