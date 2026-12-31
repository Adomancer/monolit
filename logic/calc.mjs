// A small calculator without eval. Pure JS, tested in tests/search.test.mjs.
const FUNCTIONS = { sqrt: Math.sqrt, sin: Math.sin, cos: Math.cos, tan: Math.tan, log: Math.log10, ln: Math.log, abs: Math.abs, round: Math.round };
const CONSTANTS = { pi: Math.PI, e: Math.E };

// Returns a number, or null when the text is not a sum.
export function calculate(text) {
    const source = text.trim().replace(/^=/, "").replace(/×/g, "*").replace(/÷/g, "/").toLowerCase();
    const tokens = source.match(/\d+(?:[.,]\d+)?|\.\d+|[a-z]+|[-+*/^%()]|\S/g) ?? [];
    if (!tokens.some(t => /^[-+*/^%]$/.test(t) || FUNCTIONS.hasOwnProperty(t))) return null;
    let i = 0;
    function fail() { throw new Error("not a sum"); }
    function sum() { let v = product(); while (tokens[i] === "+" || tokens[i] === "-") v = tokens[i++] === "+" ? v + product() : v - product(); return v; }
    function product() { let v = unary(); while (tokens[i] === "*" || tokens[i] === "/") v = tokens[i++] === "*" ? v * unary() : v / unary(); return v; }
    function unary() { if (tokens[i] === "-") { i++; return -unary(); } if (tokens[i] === "+") { i++; return unary(); } return power(); }
    function power() { let v = atom(); while (tokens[i] === "%") { i++; v /= 100; } if (tokens[i] === "^") { i++; return v ** unary(); } return v; }
    function atom() {
        const t = tokens[i++];
        if (t === undefined) fail();
        if (/^[\d.]/.test(t)) return Number(t.replace(",", "."));
        if (t === "(") { const v = sum(); if (tokens[i++] !== ")") fail(); return v; }
        if (CONSTANTS.hasOwnProperty(t)) return CONSTANTS[t];
        if (FUNCTIONS.hasOwnProperty(t) && tokens[i] === "(") return FUNCTIONS[t](atom());
        return fail();
    }
    try {
        const v = sum();
        return i === tokens.length && Number.isFinite(v) ? Number(v.toPrecision(12)) : null;
    } catch (e) { return null; }
}
