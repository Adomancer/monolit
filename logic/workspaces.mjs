// Which workspaces the bar shows. Pure JS, tested in tests/workspaces.test.mjs.
// open: [{ id, windows, urgent }] for one monitor. Special workspaces have negative ids.
export function cells(open, activeId, base) {
    const byId = new Map(open.filter(w => w.id > 0).map(w => [w.id, w]));
    const ids = new Set(Array.from({ length: base }, (_, i) => i + 1));
    for (const w of byId.values()) if (w.windows > 0) ids.add(w.id);
    if (activeId > 0) ids.add(activeId);
    return [...ids].sort((a, b) => a - b).map(id => ({
        id,
        state: id === activeId ? "active" : byId.get(id)?.urgent ? "urgent" : byId.get(id)?.windows > 0 ? "used" : "empty",
    }));
}
// The next workspace when scrolling, clamped to the shown ones.
export function step(list, activeId, delta) {
    const i = list.findIndex(c => c.id === activeId);
    return i < 0 ? activeId : list[Math.min(list.length - 1, Math.max(0, i + delta))].id;
}
export function windowTitle(appName, title) {
    if (!title) return appName || "";
    if (!appName || title.toLowerCase().includes(appName.toLowerCase())) return title;
    return `${appName}, ${title}`;
}
