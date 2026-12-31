// The Lua that Hyprland runs for the window options. Pure JS, tested in tests/windows.test.mjs.
const CONFIG = {
    "windows.gapsIn": v => `general = { gaps_in = ${v} }`,
    "windows.gapsOut": v => `general = { gaps_out = ${v} }`,
    "windows.border": v => `general = { border_size = ${v} }`,
    "windows.rounding": v => `decoration = { rounding = ${v} }`,
    "windows.inactive": v => `decoration = { inactive_opacity = ${v / 100} }`,
};
export const KEYS = Object.keys(CONFIG);

export function options(values, keys) {
    return keys.map(k => `hl.config({ ${CONFIG[k](Number(values[k]))} })`).join(" ");
}
export function border(accent, muted) {
    const rgb = c => `"rgb(${c.slice(-6)})"`;
    return `hl.config({ general = { col = { active_border = ${rgb(accent)}, inactive_border = ${rgb(muted)} } } })`;
}
// The settings window is rounded by Hyprland. The rule starts out in hypr/monolit.lua; this one follows the roundness.
export function settingsWindow(rounding) {
    return `hl.window_rule({ name = "monolit-settings", match = { class = "org.quickshell", title = "Monolit" }, float = true, center = true, rounding = ${rounding} })`;
}
// Blur behind the shell. The picture and the editor fill the screen, so they are left out.
export function blur(on) {
    const rule = `hl.layer_rule({ name = "monolit-blur", match = { namespace = "monolit-(bar|panel|notifications|osd)" }, blur = ${on}, ignore_alpha = 0.2 })`;
    return on ? `hl.config({ decoration = { blur = { enabled = true } } }) ${rule}` : rule;
}
