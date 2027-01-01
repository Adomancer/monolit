pragma Singleton
import QtQuick
import Quickshell
import qs.theme

// For the tests: looks at what is drawn and reports text on text, text that is cut off or sticks out of its shape,
// and corners that do not share a centre with the shape around them. Windows take part through Watched.
Singleton {
    id: root
    readonly property bool on: Quickshell.env("MONOLIT_TEST") === "1"
    property var windows: []
    function report(): string {
        return windows.map(w => { let top = w; while (top.parent) top = top.parent; return look(top, ["settings", "editor"].includes(w.name)).map(f => `${w.name}: ${f}`); }).reduce((all, l) => all.concat(l), []).filter((f, i, all) => all.indexOf(f) === i).join("\n");
    }

    function cut(a: var, b: var): var { const x = Math.max(a.x, b.x), y = Math.max(a.y, b.y); return { x, y, w: Math.min(a.x + a.w, b.x + b.w) - x, h: Math.min(a.y + a.h, b.y + b.h) - y }; }
    function corners(item: var): var { const most = Math.min(item.width, item.height) / 2; return ["topLeft", "topRight", "bottomLeft", "bottomRight"].map(c => Math.min(most, item[`${c}Radius`] ?? item.radius)); }
    function look(top: var, still: bool): list<string> {
        const texts = [], cuts = [], found = [], say = (what, a, b) => found.push(`${what}: ${a}${b ? ` / ${b}` : ""}`);
        const far = 1e5, whole = { x: 0, y: 0, w: top.width, h: top.height };
        const words = new Set(Object.values(I18n.table));
        const visit = (item, clip, shape, opacity, trail) => {
            const isText = item.contentWidth !== undefined && item.text !== undefined && item.font !== undefined;
            // A text without any width still draws all of its letters.
            // The animated lyrics are always on the move, and their corners change shape.
            if (item.objectName === "stage") return;
            if (!item.visible || opacity * item.opacity < .02 || (!isText || item.elide || item.clip) && (item.width <= 0 || item.height <= 0)) return;
            opacity *= item.opacity;
            const p = item.mapToItem(top, 0, 0), box = { x: p.x, y: p.y, w: item.width, h: item.height };
            if (isText && String(item.text).trim()) {
                const w = item.contentWidth, h = item.contentHeight, hA = item.effectiveHorizontalAlignment ?? item.horizontalAlignment, vA = item.verticalAlignment;
                const inner = { l: item.leftPadding ?? 0, r: item.rightPadding ?? 0, t: item.topPadding ?? 0, b: item.bottomPadding ?? 0 };
                const dx = hA === Text.AlignRight ? box.w - inner.r - w : hA === Text.AlignHCenter ? (box.w + inner.l - inner.r - w) / 2 : inner.l;
                const dy = vA === Text.AlignBottom ? box.h - inner.b - h : vA === Text.AlignVCenter ? (box.h + inner.t - inner.b - h) / 2 : inner.t;
                // Capitals and digits leave about a quarter of the line empty above and below.
                const t = { x: box.x + dx, y: box.y + dy + h * .22, w, h: h * .56 }, seen = cut(cut(t, clip), whole), name = `"${String(item.text).slice(0, 24)}"`;
                if (seen.w > t.w * .5 && seen.h > t.h * .5) {
                    if (shape && !item.clip && (t.x < shape.x - 1 || t.x + t.w > shape.x + shape.w + 1 || t.y < shape.y - 1 || t.y + t.h > shape.y + shape.h + 1) && cut(t, clip).w === t.w) say("sticks out", name);
                    if (!item.elide && !item.clip && item.width + 1 < w && item.wrapMode === Text.NoWrap && item.implicitWidth > item.width + 1) say("too wide", name);
                    texts.push({ name, box: t, trail });
                    // Names from elsewhere may be too long; the words of the interface have to fit.
                    if (item.truncated && words.has(String(item.text))) say("cut short", name);
                }
                // What scrolls may be cut, and a field follows its caret; anything else has too little room.
                const left = cut(t, clip);
                if (!item.clip && (item.cursorPosition === undefined && left.w < t.w - 2 || !clip.scrolls && left.h < t.h - 2)) cuts.push({ name, box: t });
                else cuts.push({ name, box: t, fine: true });
                // Other windows keep what they hide beyond their edge.
                if (still && !clip.scrolls && opacity > .9 && (t.y > whole.h || t.x > whole.w)) say("outside the window", name);
            }
            const drawn = item.radius !== undefined && item.color !== undefined && (item.color.a > .02 || item.border?.width > 1.5);
            if (drawn && !isText) {
                const r = corners(item);
                if (Metrics.roundness === 0 && Math.min(box.w, box.h) >= 16 && r[0] > .5 && item.objectName !== "ring") say("still round", `${Math.round(box.w)}x${Math.round(box.h)}`);
                if (shape && item.objectName !== "ring") {
                    const gaps = { l: box.x - shape.x, r: shape.x + shape.w - box.x - box.w, t: box.y - shape.y, b: shape.y + shape.h - box.y - box.h };
                    [[gaps.l, gaps.t], [gaps.r, gaps.t], [gaps.l, gaps.b], [gaps.r, gaps.b]].forEach(([a, b], i) => {
                        // Only where the inner corner really lies in the outer one, equally far from both edges.
                        if (a < .5 || Math.min(box.w, box.h) < 16 || Math.abs(a - b) > 1.5 || a >= shape.r[i] || r[i] >= Math.min(box.w, box.h) / 2 - .5) return;
                        const want = Math.max(Metrics.xs, shape.r[i] - a);
                        if (Math.abs(r[i] - want) > 1.5) say("corner", `${Math.round(box.w)}x${Math.round(box.h)} is ${Math.round(r[i])}, wants ${Math.round(want)}`, `inside ${Math.round(shape.w)}x${Math.round(shape.h)} r${Math.round(shape.r[i])}`);
                    });
                }
                shape = Object.assign({ r }, box);
            }
            if (item.clip || item.contentInsideBorder !== undefined) clip = Object.assign(cut(clip, box), { scrolls: clip.scrolls || item.contentY !== undefined });   // the second is a ClippingRectangle
            for (const child of item.children) visit(child, clip, shape, opacity, [...trail, item]);
        };
        visit(top, { x: -far, y: -far, w: far * 2, h: far * 2 }, null, 1, []);
        // A fill shows part of a text that also lies there in full, in the other colour.
        for (const c of cuts) if (!c.fine && !cuts.some(o => o.fine && o.name === c.name && Math.abs(o.box.x - c.box.x) < 3 && Math.abs(o.box.y - c.box.y) < 3)) say("cut off", c.name);
        texts.forEach((a, i) => texts.slice(i + 1).forEach(b => {
            const c = cut(a.box, b.box);
            // The same word drawn twice flips its colour under a fill; that is meant.
            if (c.w > 2 && c.h > 2 && a.name !== b.name) say("on top of each other", a.name, b.name);
        }));
        return [...new Set(found)];
    }
}
