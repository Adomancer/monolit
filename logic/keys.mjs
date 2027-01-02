// The shortcuts Hyprland knows, ready to show. Pure JS, tested in tests/keys.test.mjs.
// From a Lua config Hyprland tells only the kind of action, never the command, so the words come from a bind's `description`.
import { match } from "./search.mjs";

const MODS = [[64, "SUPER"], [4, "CTRL"], [8, "ALT"], [1, "SHIFT"]];
const ARROWS = ["left", "right", "up", "down"];
// Actions on windows that explain themselves; each has a text `does.NAME`.
export const KNOWN = ["focus", "move", "resize", "drag", "close", "fullscreen", "float", "exit"];
export const GROUPS = ["monolit", "windows", "own", "hardware"];

// "XF86AudioRaiseVolume" is "Audio Raise Volume". What `cap.NAME` translates stays as it is.
function cap(bind) {
    if (!bind.key) return `code ${bind.keycode}`;
    if (bind.key.startsWith("XF86")) return bind.key.slice(4).replace(/([a-z])([A-Z])/g, "$1 $2");
    return bind.key.startsWith("mouse") ? bind.key.toLowerCase() : bind.key.length === 1 ? bind.key.toUpperCase() : bind.key.toLowerCase();
}
const kind = bind => /^[0-9]$/.test(bind.key) ? "digits" : ARROWS.includes(bind.key.toLowerCase()) ? "arrows" : "";

// Returns [{ group, text, caps }]. `text` is an i18n key or the user's own words. Ten workspaces, or four directions, are one row.
export function rows(binds) {
    const out = [], seen = new Map();
    for (const b of binds) {
        // Those of a submap only work inside it; those that pass the key on are not shortcuts.
        if (b.submap || b.non_consuming) continue;
        const does = b.dispatcher.replace(/^HL\.Dispatcher\((.*)\)$/, "$1"), lua = does !== b.dispatcher, many = kind(b);
        const text = b.description || (KNOWN.includes(does) ? `does.${does}${many === "digits" && ["focus", "move"].includes(does) ? ".workspace" : ""}` : lua ? does === "exec_cmd" ? "does.command" : does : `${b.dispatcher} ${b.arg}`.trim());
        const group = (b.key ?? "").startsWith("XF86") ? "hardware" : text.startsWith("key.") ? "monolit" : text.startsWith("does.") && text !== "does.command" ? "windows" : "own";
        const mods = MODS.filter(([bit]) => b.modmask & bit).map(m => m[1]), id = many && [many, b.modmask, text].join();
        if (id && seen.has(id)) { const row = seen.get(id); row.caps = [...mods, many]; continue; }
        const row = { group, text, caps: [...mods, cap(b)] };
        if (id) seen.set(id, row);
        out.push(row);
    }
    return [].concat(...GROUPS.map(g => out.filter(r => r.group === g)));
}
// With names and caps as the user reads them, and a heading before each group.
export function list(all, query, say) {
    const words = query.trim().split(/[\s+]+/).filter(Boolean), out = [];
    let group = "";
    for (const r of all) {
        const name = say(r.text), caps = r.caps.map(c => say(`cap.${c}`, c));
        // Every word has to be in the name or be one of the keys, so "super shift" works too.
        // One or two letters mean a key or the start of a word, not any word with them in it.
        if (!words.every(w => match(w, name) >= (w.length < 3 ? 75 : 50) || caps.some(c => match(w, c) >= 75))) continue;
        if (r.group !== group) { group = r.group; out.push({ heading: say(`keys.${group}`) }); }
        out.push({ name, caps });
    }
    return out;
}
