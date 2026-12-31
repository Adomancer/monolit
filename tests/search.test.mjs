import test from "node:test";
import assert from "node:assert/strict";
import { match, rank } from "../logic/search.mjs";
import { calculate } from "../logic/calc.mjs";
import { parse, filter } from "../logic/clips.mjs";

const apps = ["Firefox", "Files", "Visual Studio Code", "Profile Editor", "LibreOffice Writer"].map(name => ({ id: name, name, extra: name === "Firefox" ? ["Web Browser"] : [] }));
const names = (q, uses = {}) => rank(q, apps, uses, 10).map(a => a.name);
test("ranking", () => {
    assert.equal(names("fi")[0], "Files");
    assert.equal(names("fi", { Firefox: 20 })[0], "Firefox");
    assert.deepEqual(names("vsc"), ["Visual Studio Code"]);
    assert.deepEqual(names("browser"), ["Firefox"]);
    assert.deepEqual(names("frfx"), ["Firefox"]);
    assert.deepEqual(names("zzz"), []);
    assert.equal(names("", { "Profile Editor": 3 })[0], "Profile Editor");
    assert.ok(match("cafe", "Café") === 100);
});
test("calculator", () => {
    const cases = { "2+2*3": 8, "(2+2)*3": 12, "-2^2": -4, "2^3^2": 512, "10%*50": 5, "0.1+0.2": 0.3, "sqrt(16)+1": 5, "=7/2": 3.5, "1,5*2": 3, "3 × 4": 12, "2*-3": -6 };
    for (const [q, v] of Object.entries(cases)) assert.equal(calculate(q), v, q);
    for (const q of ["", "2", "firefox", "2+", "1/0", "(1+2", "c++", "gtk-3", "constructor(1)", "x-1"]) assert.equal(calculate(q), null, q);
});
test("clipboard list", () => {
    const clips = parse("12\thello\tworld\n11\t[[ binary data 14 KiB png 320x200 ]]\n\n10\tplain [[ binary data ]]");
    assert.deepEqual(clips.map(c => [c.id, c.image, c.text]), [["12", false, "hello\tworld"], ["11", true, "320 × 200"], ["10", false, "plain [[ binary data ]]"]]);
    assert.deepEqual(filter(clips, "WORLD").map(c => c.id), ["12"]);
});
