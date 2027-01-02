// Where everything lies in the overview. Pure JS, tested in tests/overview.test.mjs.
// A workspace is a pillar: a base with its number, and on it one stone per window. The open pillar is as wide as
// it can be, and there the stones lie where the windows are.
export const mix = (a, b, t) => a + (b - a) * t;
export const between = (a, b, t) => ({ x: mix(a.x, b.x, t), y: mix(a.y, b.y, t), w: mix(a.w, b.w, t), h: mix(a.h, b.h, t) });

// s: { width, height, margin, gap, base, column }. `column` is the width of a closed pillar when there is room for it.
export function plan(count, s) {
    const inner = s.width - s.margin * 2, others = Math.max(0, count - 1), aspect = s.width / s.height;
    const column = others ? Math.max(s.column / 3, Math.min(s.column, inner * .5 / others - s.gap)) : s.column;
    const tall = s.height - s.margin * 2 - s.base - s.gap;
    const open = Math.max(s.column, Math.min(inner - others * (column + s.gap), tall * aspect));
    const all = open + others * (column + s.gap);
    return { column, open, left: (s.width - all) / 2, floor: s.height - s.margin - s.base - s.gap, aspect, tall };
}
export const pillar = (p, gap, i, open) => ({ x: p.left + i * (p.column + gap) + (i > open ? p.open - p.column : 0), w: i === open ? p.open : p.column });
// The stones of a closed pillar, from the floor up. Many of them get flatter instead of leaving the screen.
export function stone(p, gap, x, w, i, count, height) {
    const h = Math.min(height, p.tall / count - gap);
    return { x, y: p.floor - (i + 1) * h - i * gap, w, h };
}
// The screen in small, standing on the floor.
export const stage = (p, x, w) => ({ x, y: p.floor - w / p.aspect, w, h: w / p.aspect });
// `win` and `screen` in the same pixels. `edge` keeps some air around a window, so its round corners stay inside the stage's.
export function spread(win, screen, st, edge = 0) {
    const k = st.w / screen.w;
    return { x: st.x + (win.x - screen.x) * k + edge, y: st.y + (win.y - screen.y) * k + edge, w: Math.max(1, win.w * k - edge * 2), h: Math.max(1, win.h * k - edge * 2) };
}
// Left to right and top to bottom, as on the screen; what floats comes last.
export function order(windows) {
    return [...windows].sort((a, b) => a.floating - b.floating || a.x - b.x || a.y - b.y || (a.id < b.id ? -1 : 1));
}
// The shown workspaces, and an empty one after them to move something to.
export function ids(cells) {
    const last = cells[cells.length - 1];
    return [...cells.map(c => c.id), ...(last && last.state !== "empty" ? [last.id + 1] : [])];
}
export const under = (pillars, x) => { const i = pillars.findIndex(p => x >= p.x && x < p.x + p.w); return i; };
