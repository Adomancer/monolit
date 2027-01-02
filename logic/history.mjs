// Notifications as they are kept on disk. Pure JS without object spread, which QML's engine lacks; tested in tests/history.test.mjs.
export const KEEP = 50, DAYS = 7;
const text = (v, most) => typeof v === "string" ? v.slice(0, most) : "";

// What is left of a notification once its sender is gone: no buttons, and only pictures that are files.
export function entry(n, time) {
    // Quickshell hands a picture named by its path, or an icon by its name, on as "image://icon/...".
    const icon = /^image:\/\/icon\/([^?]+)/.exec(n.image ?? "")?.[1] ?? "", image = icon.startsWith("/") ? icon : n.image ?? "";
    const file = /^(file:\/\/)?\//.test(image) ? image : "";
    return { stored: true, id: n.id, time, appName: text(n.appName, 200), appIcon: text(n.appIcon || (icon.startsWith("/") ? "" : icon), 1000), image: text(file, 1000), summary: text(n.summary, 500), body: text(n.body, 4000), urgency: n.urgency, actions: [], edit: text(n.edit ?? n.hints?.["x-monolit-edit"], 1000) };
}
export const same = (a, b) => a.id === b.id && a.summary === text(b.summary, 500) && a.body === text(b.body, 4000);
// Returns the entries, newest first, without those that are too old. null when the file is broken.
export function parse(raw, now) {
    if (!raw.trim()) return [];
    try {
        const read = JSON.parse(raw);
        if (read.version !== 1 || !Array.isArray(read.entries)) return null;
        return read.entries.filter(e => e && Number.isFinite(e.time) && now - e.time < DAYS * 86400000)
            .map(e => entry(Object.assign({}, e, { urgency: [0, 1, 2].includes(e.urgency) ? e.urgency : 1 }), Math.min(e.time, now))).slice(0, KEEP);
    } catch (e) { return null; }
}
export function serialize(entries) {
    const kept = entries.slice(0, KEEP).map(e => Object.assign({}, e, { stored: undefined, actions: undefined }));    // undefined is not written
    return JSON.stringify({ version: 1, entries: kept }) + "\n";
}
