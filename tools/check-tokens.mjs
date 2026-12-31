// Fails when a colour, size, duration or curve is written outside theme/. Usage: node tools/check-tokens.mjs
import fs from "node:fs";
import path from "node:path";

const root = path.resolve(import.meta.dirname, "..");
const RULES = [
    [/"#[0-9a-f]{3,8}"/i, "colour"],
    [/\b(duration|pixelSize|pointSize|radius)\s*:\s*[\d.]*[1-9]/, "size or duration"],
    [/\b(spacing|\w*[mM]argins?|padding|\w+Padding)\s*:\s*-?[\d.]*[1-9]/, "spacing"],
    [/bezierCurve\s*:\s*\[|SpringAnimation|Animation\.Infinite|gradient\s*:/, "motion or effect"],
];
export function check(text) {
    return text.split("\n").flatMap((line, i) => {
        if (line.includes("// token-ok:")) return [];
        const code = line.replace(/(^|\s)\/\/.*$/, "");
        return RULES.filter(([re]) => re.test(code)).map(([, what]) => `${i + 1}: ${what}: ${line.trim()}`);
    });
}
export function checkRepo() {
    const found = [];
    for (const dir of ["components", "services", "surfaces", "widgets"]) {
        if (!fs.existsSync(path.join(root, dir))) continue;
        for (const f of fs.readdirSync(path.join(root, dir), { recursive: true }))
            if (f.endsWith(".qml")) found.push(...check(fs.readFileSync(path.join(root, dir, f), "utf8")).map(m => `${dir}/${f}:${m}`));
    }
    return found;
}
if (process.argv[1] === import.meta.filename) {
    const found = checkRepo();
    console.log(found.join("\n") || "tokens ok");
    process.exit(found.length ? 1 : 0);
}
