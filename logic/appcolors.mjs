// Colour files for other programs, made from the accent. Pure JS, tested in tests/settings.test.mjs.
import { hexToRgb } from "./accent.mjs";
import { deepen, hsl } from "./palettes.mjs";
const channel = (hex, i) => parseInt(hex.slice(1 + i * 2, 3 + i * 2), 16);
export function mix(a, b, t) {
    return "#" + [0, 1, 2].map(i => Math.round(channel(a, i) * (1 - t) + channel(b, i) * t).toString(16).padStart(2, "0")).join("");
}
// The accents GNOME knows and their hues, for programs that take one only from the desktop.
const GNOME = { red: -9, orange: 23, yellow: 42, green: 130, teal: 180, blue: 212, purple: 282, pink: 334, red2: 351 };
export function nearest(hex) {
    const [h, s] = hsl(hexToRgb(hex));
    return s < .15 ? "slate" : Object.keys(GNOME).sort((a, b) => Math.abs(GNOME[a] - h * 360) - Math.abs(GNOME[b] - h * 360))[0].replace("2", "");
}
function gtkColors(c) {
    return { accent_color: c.accent, accent_bg_color: c.accent, accent_fg_color: c.ink, window_bg_color: c.ink, window_fg_color: c.paper, view_bg_color: c.ink, view_fg_color: c.paper, headerbar_bg_color: c.ink, headerbar_fg_color: c.paper,
        headerbar_backdrop_color: c.ink, sidebar_bg_color: c.inkRaised, sidebar_fg_color: c.paper, sidebar_backdrop_color: c.inkRaised, secondary_sidebar_bg_color: c.inkRaised, secondary_sidebar_fg_color: c.paper, secondary_sidebar_backdrop_color: c.inkRaised,
        card_bg_color: c.inkRaised, card_fg_color: c.paper, popover_bg_color: c.inkRaised, popover_fg_color: c.paper, dialog_bg_color: c.inkRaised, dialog_fg_color: c.paper };
}
// GTK 4.20 and newer take both at once, and an open window changes with the desktop's light and dark.
function gtk4(c) {
    const g = gtkColors(c), names = Object.keys(g);
    return `@media (prefers-color-scheme: ${c.light ? "light" : "dark"}) {\n  :root {\n${names.map(k => `    --${k.replace(/_/g, "-")}: ${g[k]};`).join("\n")}\n  }\n}\n`;
}
// What qt5ct and qt6ct call a colour scheme: a list in the order of QPalette::ColorRole.
function qt(c) {
    const row = (text, accent) => [text, c.inkRaised, mix(c.inkRaised, c.paper, .18), mix(c.inkRaised, c.paper, .1), mix(c.ink, "#000000", .35), mix(c.inkRaised, "#000000", .2), text, c.danger, text, c.ink, c.ink, "#000000",
        accent, c.ink, c.accent, mix(c.accent, c.muted, .5), c.inkRaised, c.ink, c.inkRaised, c.paper, c.muted].map(hex => "#ff" + hex.slice(1)).join(", ");
    return `[ColorScheme]\nactive_colors=${row(c.paper, c.accent)}\ndisabled_colors=${row(mix(c.ink, c.muted, .7), c.muted)}\ninactive_colors=${row(c.paper, c.accent)}\n`;
}
// `c` is the look in use and `other` the same one in the other mode.
export function files(c, other) {
    const normal = { red: "#ff5c5c", green: "#7fd88f", yellow: "#f2c265", blue: "#7aa7ff", magenta: "#d692ff", cyan: "#6fd6dd" };
    const names = Object.keys(normal);
    // A little of the accent in every colour keeps the set together without losing what it means.
    const tint = n => { const t = mix(normal[n], c.accent, .18); return c.light ? deepen(t, c.ink) : t; }, far = c.light ? "#000000" : "#ffffff";
    const kitty = [`background ${c.ink}`, `foreground ${c.paper}`, `cursor ${c.accent}`, `cursor_text_color ${c.ink}`, `selection_background ${c.accent}`, `selection_foreground ${c.ink}`, `url_color ${c.accent}`,
        `active_border_color ${c.accent}`, `inactive_border_color ${c.inkRaised}`, `tab_bar_background ${c.ink}`, `tab_bar_margin_color ${c.ink}`, `active_tab_background ${c.accent}`, `active_tab_foreground ${c.ink}`, `inactive_tab_background ${c.inkRaised}`, `inactive_tab_foreground ${c.muted}`,
        `color0 ${c.inkRaised}`, `color8 ${c.muted}`, `color7 ${c.paper}`, `color15 ${far}`];
    names.forEach((n, i) => kitty.push(`color${i + 1} ${tint(n)}`, `color${i + 9} ${mix(tint(n), far, .25)}`));
    const gtk = gtkColors(c);
    // Ski's own names: base is the window, mantle the panels, and each surface lies a step higher.
    const ski = { name: "Monolit", light: c.light, base: c.ink, mantle: c.inkRaised, crust: mix(c.ink, "#000000", .3), text: c.paper, subtext0: mix(c.paper, c.muted, .4), subtext1: c.muted,
        surface0: c.inkRaised, surface1: mix(c.inkRaised, c.paper, .07), surface2: mix(c.inkRaised, c.paper, .13), accent: c.accent, peach: mix(c.accent, c.paper, .3), green: tint("green"), red: tint("red"), yellow: tint("yellow") };
    return {
        "ski.json": JSON.stringify(ski, null, 2) + "\n",
        "kitty.conf": kitty.join("\n") + "\n",
        "gtk.css": Object.keys(gtk).map(k => `@define-color ${k} ${gtk[k]};`).join("\n") + "\n",
        "gtk4.css": gtk4(c) + gtk4(other),
        "qt.conf": qt(c),
        "desktop": `${c.light ? "light" : "dark"} ${nearest(c.accent)}\n`,
        "colors.json": JSON.stringify(c, null, 2) + "\n",
    };
}
