pragma Singleton
import QtQuick
import Quickshell

// For the tests: looks at what is drawn and reports text on text, text that sticks out of its shape,
// and corners that do not share a centre with the shape around them. Windows take part through Watched.
Singleton {
    id: root
    readonly property bool on: Quickshell.env("MONOLIT_TEST") === "1"
    property var windows: []
    function report(): string {
        return windows.map(w => { let top = w; while (top.parent) top = top.parent; return look(top).map(f => `${w.name}: ${f}`); }).reduce((all, l) => all.concat(l), []).filter((f, i, all) => all.indexOf(f) === i).join("\n");
    }

    function cut(a: var, b: var): var { const x = Math.max(a.x, b.x), y = Math.max(a.y, b.y); return { x, y, w: Math.min(a.x + a.w, b.x + b.w) - x, h: Math.min(a.y + a.h, b.y + b.h) - y }; }
    function corners(item: var): var { const most = Math.min(item.width, item.height) / 2; return ["topLeft", "topRight", "bottomLeft", "bottomRight"].map(c => Math.min(most, item[`${c}Radius`] ?? item.radius)); }
    function look(top: var): list<string> {
        const texts = [], found = [], say = (what, a, b) => found.push(`${what}: ${a}${b ? ` / ${b}` : ""}`);
        const visit = (item, clip, shape, opacity, trail) => {
            if (!item.visible || opacity * item.opacity < .02 || item.width <= 0 || item.height <= 0) return;
            opacity *= item.opacity;
            const p = item.mapToItem(top, 0, 0), box = { x: p.x, y: p.y, w: item.width, h: item.height };
            const isText = item.contentWidth !== undefined && item.text !== undefined && item.font !== undefined;
            if (isText && String(item.text).trim()) {
                const w = item.contentWidth, h = item.contentHeight, hA = item.effectiveHorizontalAlignment ?? item.horizontalAlignment, vA = item.verticalAlignment;
                const inner = { l: item.leftPadding ?? 0, r: item.rightPadding ?? 0, t: item.topPadding ?? 0, b: item.bottomPadding ?? 0 };
                const dx = hA === Text.AlignRight ? box.w - inner.r - w : hA === Text.AlignHCenter ? (box.w + inner.l - inner.r - w) / 2 : inner.l;
                const dy = vA === Text.AlignBottom ? box.h - inner.b - h : vA === Text.AlignVCenter ? (box.h + inner.t - inner.b - h) / 2 : inner.t;
                // Capitals and digits leave about a quarter of the line empty above and below.
                const t = { x: box.x + dx, y: box.y + dy + h * .22, w, h: h * .56 }, seen = cut(t, clip), name = `"${String(item.text).slice(0, 24)}"`;
                if (seen.w > t.w * .5 && seen.h > t.h * .5) {
                    if (shape && !item.clip && (t.x < shape.x - 1 || t.x + t.w > shape.x + shape.w + 1 || t.y < shape.y - 1 || t.y + t.h > shape.y + shape.h + 1) && seen.w === t.w) say("sticks out", name);
                    if (!item.elide && !item.clip && item.width + 1 < w && item.wrapMode === Text.NoWrap && item.implicitWidth > item.width + 1) say("too wide", name);
                    texts.push({ name, box: t, trail });
                }
            }
            const drawn = item.radius !== undefined && item.color !== undefined && (item.color.a > .02 || item.border?.width > 1.5);
            if (drawn && !isText) {
                const r = corners(item);
                if (shape && item.objectName !== "ring") {
                    const gaps = { l: box.x - shape.x, r: shape.x + shape.w - box.x - box.w, t: box.y - shape.y, b: shape.y + shape.h - box.y - box.h };
                    [[gaps.l, gaps.t], [gaps.r, gaps.t], [gaps.l, gaps.b], [gaps.r, gaps.b]].forEach(([a, b], i) => {
                        // Only where the inner corner really lies in the outer one, equally far from both edges.
                        if (a < .5 || Math.abs(a - b) > 1.5 || a >= shape.r[i] || r[i] >= Math.min(box.w, box.h) / 2 - .5) return;
                        const want = Math.max(4, shape.r[i] - a);
                        if (Math.abs(r[i] - want) > 1.5) say("corner", `${Math.round(box.w)}x${Math.round(box.h)} is ${Math.round(r[i])}, wants ${Math.round(want)}`, `inside ${Math.round(shape.w)}x${Math.round(shape.h)} r${Math.round(shape.r[i])}`);
                    });
                }
                shape = Object.assign({ r }, box);
            }
            if (item.clip || item.contentInsideBorder !== undefined) clip = cut(clip, box);   // the second is a ClippingRectangle
            for (const child of item.children) visit(child, clip, shape, opacity, [...trail, item]);
        };
        const whole = { x: 0, y: 0, w: top.width, h: top.height };
        visit(top, whole, null, 1, []);
        texts.forEach((a, i) => texts.slice(i + 1).forEach(b => {
            const c = cut(a.box, b.box);
            // The same word drawn twice flips its colour under a fill; that is meant.
            if (c.w > 2 && c.h > 2 && a.name !== b.name) say("on top of each other", a.name, b.name);
        }));
        return [...new Set(found)];
    }
}
