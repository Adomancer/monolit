import test from "node:test";
import assert from "node:assert/strict";
import { pilihAksen, kontras, rgbKeOklch, oklchKeHex, hexKeRgb, HITAM, CADANGAN } from "../logika/aksen.mjs";

test("kontras hitam-putih 21", () => assert.ok(Math.abs(kontras("#000000", "#ffffff") - 21) < 0.01));
test("bolak-balik oklch menjaga warna", () => {
    for (const h of ["#ff8f9f", "#336699", "#808080"]) {
        const balik = hexKeRgb(oklchKeHex(rgbKeOklch(hexKeRgb(h)))), asal = hexKeRgb(h);
        balik.forEach((v, i) => assert.ok(Math.abs(v - asal[i]) < 0.03, h));
    }
});
test("wallpaper tanpa warna memakai cadangan", () => {
    assert.equal(pilihAksen(["#101010", "#888888", "#f0f0f0"]), CADANGAN);
    assert.equal(pilihAksen([]), CADANGAN);
});
test("semua rona terbaca di atas hitam", () => {
    for (let h = 0; h < 360; h += 5)
        for (const L of [0.2, 0.5, 0.9]) {
            const a = pilihAksen([oklchKeHex([L, 0.12, h * Math.PI / 180])]);
            assert.ok(kontras(a, HITAM) >= 4.5, `${h} ${L} ${a}`);
        }
});
test("warna jenuh menang atas warna kusam", () => {
    const h = rgbKeOklch(hexKeRgb(pilihAksen(["#5a5560", "#e0506a", "#2a2c40"])))[2];
    assert.ok(Math.abs(h - rgbKeOklch(hexKeRgb("#e0506a"))[2]) < 0.1);
});
