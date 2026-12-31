// Ranking for the launcher. Pure JS, tested in tests/search.test.mjs.
const fold = s => String(s ?? "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");

// 0 means no match. Prefix, then word start, initials, substring, letters in order.
export function match(query, text) {
    const q = fold(query).trim(), t = fold(text);
    if (!q || !t) return 0;
    if (t === q) return 100;
    if (t.startsWith(q)) return 90 - Math.min(10, (t.length - q.length) / 4);
    const words = t.split(/[^\p{L}\p{N}]+/u).filter(Boolean);
    if (words.some(w => w.startsWith(q))) return 75;
    if (q.length > 1 && words.map(w => w[0]).join("").startsWith(q)) return 70;
    if (t.includes(q)) return 55;
    if (q.includes(" ") && q.split(/\s+/).every(p => t.includes(p))) return 50;
    if (q.length < 3) return 0;
    let at = -1, gaps = 0;
    for (const ch of q) {
        const next = t.indexOf(ch, at + 1);
        if (next < 0) return 0;
        if (at >= 0) gaps += next - at - 1;
        at = next;
    }
    return gaps <= q.length ? 30 - gaps : 0;
}
// items: [{ id, name, extra: [strings] }], uses: { id: count }. An empty query lists by use, then by name.
export function rank(query, items, uses, limit) {
    const often = id => Math.min(12, 4 * Math.log2(1 + (uses[id] ?? 0)));
    const scored = [];
    for (const item of items) {
        if (!query.trim()) { scored.push([often(item.id), item]); continue; }
        const own = match(query, item.name);
        const other = Math.max(0, ...(item.extra ?? []).map(x => match(query, x))) * 0.5;
        const best = Math.max(own, other);
        if (best > 0) scored.push([best + often(item.id), item]);
    }
    return scored.sort((a, b) => b[0] - a[0] || a[1].name.localeCompare(b[1].name)).slice(0, limit).map(s => s[1]);
}

// Where the launcher sends what it cannot find here.
export const ENGINES = {
    google: { name: "Google", url: "https://www.google.com/search?q=" },
    duckduckgo: { name: "DuckDuckGo", url: "https://duckduckgo.com/?q=" },
    brave: { name: "Brave", url: "https://search.brave.com/search?q=" },
};
