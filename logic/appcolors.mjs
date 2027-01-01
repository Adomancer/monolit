// Colour files for other programs, made from the accent. Pure JS, tested in tests/settings.test.mjs.
const channel = (hex, i) => parseInt(hex.slice(1 + i * 2, 3 + i * 2), 16);
export function mix(a, b, t) {
    return "#" + [0, 1, 2].map(i => Math.round(channel(a, i) * (1 - t) + channel(b, i) * t).toString(16).padStart(2, "0")).join("");
}
export function files(c) {
    const normal = { red: "#ff5c5c", green: "#7fd88f", yellow: "#f2c265", blue: "#7aa7ff", magenta: "#d692ff", cyan: "#6fd6dd" };
    const names = Object.keys(normal);
    // A little of the accent in every colour keeps the set together without losing what it means.
    const tint = n => mix(normal[n], c.accent, .18);
    const kitty = [`background ${c.ink}`, `foreground ${c.paper}`, `cursor ${c.accent}`, `cursor_text_color ${c.ink}`, `selection_background ${c.accent}`, `selection_foreground ${c.ink}`, `url_color ${c.accent}`,
        `active_border_color ${c.accent}`, `inactive_border_color ${c.inkRaised}`, `tab_bar_background ${c.ink}`, `tab_bar_margin_color ${c.ink}`, `active_tab_background ${c.accent}`, `active_tab_foreground ${c.ink}`, `inactive_tab_background ${c.inkRaised}`, `inactive_tab_foreground ${c.muted}`,
        `color0 ${c.inkRaised}`, `color8 ${c.muted}`, `color7 ${c.paper}`, "color15 #ffffff"];
    names.forEach((n, i) => kitty.push(`color${i + 1} ${tint(n)}`, `color${i + 9} ${mix(tint(n), "#ffffff", .25)}`));
    const gtk = { accent_color: c.accent, accent_bg_color: c.accent, accent_fg_color: c.ink, window_bg_color: c.ink, window_fg_color: c.paper, view_bg_color: c.ink, view_fg_color: c.paper, headerbar_bg_color: c.ink, headerbar_fg_color: c.paper,
        sidebar_bg_color: c.inkRaised, sidebar_fg_color: c.paper, card_bg_color: c.inkRaised, card_fg_color: c.paper, popover_bg_color: c.inkRaised, popover_fg_color: c.paper, dialog_bg_color: c.inkRaised, dialog_fg_color: c.paper };
    // Ski's own names: base is the window, mantle the panels, and each surface lies a step higher.
    const ski = { name: "Monolit", light: false, base: c.ink, mantle: c.inkRaised, crust: mix(c.ink, "#000000", .3), text: c.paper, subtext0: mix(c.paper, c.muted, .4), subtext1: c.muted,
        surface0: c.inkRaised, surface1: mix(c.inkRaised, c.paper, .07), surface2: mix(c.inkRaised, c.paper, .13), accent: c.accent, peach: mix(c.accent, c.paper, .3), green: tint("green"), red: tint("red"), yellow: tint("yellow") };
    return {
        "ski.json": JSON.stringify(ski, null, 2) + "\n",
        "kitty.conf": kitty.join("\n") + "\n",
        "gtk.css": Object.keys(gtk).map(k => `@define-color ${k} ${gtk[k]};`).join("\n") + "\n",
        "colors.json": JSON.stringify(c, null, 2) + "\n",
    };
}
