// Which parts the bar has and where: "workspaces | title | tray status clock". Pure JS, tested in tests/barlayout.test.mjs.
export const PARTS = ["launcher", "workspaces", "title", "tray", "volume", "status", "clock", "power"];
export const SECTIONS = ["left", "centre", "right", "off"];

// Returns { left, centre, right, off }, or null when the text is not a layout.
export function parse(text) {
    const groups = String(text).split("|").map(g => g.trim().split(/\s+/).filter(Boolean));
    if (groups.length !== 3) return null;
    const used = [].concat(...groups);
    if (used.some(p => !PARTS.includes(p)) || new Set(used).size !== used.length) return null;
    return { left: groups[0], centre: groups[1], right: groups[2], off: PARTS.filter(p => !used.includes(p)) };
}
export const format = l => [l.left, l.centre, l.right].map(g => g.join(" ")).join(" | ");

// Puts a part at a place in a section and returns the new text. "off" keeps its own order.
export function place(text, part, section, index) {
    const l = parse(text);
    if (!l || !PARTS.includes(part) || !SECTIONS.includes(section)) return text;
    for (const s of SECTIONS) l[s] = l[s].filter(p => p !== part);
    l[section].splice(Math.max(0, Math.min(l[section].length, index)), 0, part);
    return format(l);
}
// One step with an arrow key: dx crosses sections, dy changes the order.
export function nudge(text, part, dx, dy) {
    const l = parse(text), from = l && SECTIONS.findIndex(s => l[s].includes(part));
    if (!l || from < 0) return text;
    const at = l[SECTIONS[from]].indexOf(part);
    return place(text, part, SECTIONS[Math.max(0, Math.min(SECTIONS.length - 1, from + dx))], at + dy);
}
