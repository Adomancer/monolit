import test from "node:test";
import assert from "node:assert/strict";
import { pickAccent, contrast, rgbToOklch, oklchToHex, hexToRgb, INK, FALLBACK } from "../logic/accent.mjs";

test("black on white has a contrast of 21", () => assert.ok(Math.abs(contrast("#000000", "#ffffff") - 21) < 0.01));
test("a round trip through oklch keeps the colour", () => {
    for (const hex of ["#ff8f9f", "#336699", "#808080"]) {
        const back = hexToRgb(oklchToHex(rgbToOklch(hexToRgb(hex)))), original = hexToRgb(hex);
        back.forEach((v, i) => assert.ok(Math.abs(v - original[i]) < 0.03, hex));
    }
});
test("a colourless wallpaper uses the fallback", () => {
    assert.equal(pickAccent(["#101010", "#888888", "#f0f0f0"]), FALLBACK);
    assert.equal(pickAccent([]), FALLBACK);
});
test("every hue is readable on ink", () => {
    for (let h = 0; h < 360; h += 5)
        for (const L of [0.2, 0.5, 0.9]) {
            const accent = pickAccent([oklchToHex([L, 0.12, h * Math.PI / 180])]);
            assert.ok(contrast(accent, INK) >= 4.5, `${h} ${L} ${accent}`);
        }
});
test("a saturated colour beats a dull one", () => {
    const hue = rgbToOklch(hexToRgb(pickAccent(["#5a5560", "#e0506a", "#2a2c40"])))[2];
    assert.ok(Math.abs(hue - rgbToOklch(hexToRgb("#e0506a"))[2]) < 0.1);
});
