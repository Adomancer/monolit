// Lyric formats. All return [{ time, end, text, words: [{ text, start, end }] | null }] in seconds, sorted.
// Pure JS, tested in tests/lyrics.test.mjs.
const STAMP = /\[(\d+):(\d{1,2})(?:[.:](\d{1,3}))?\]/g;
const seconds = (m, s, f) => +m * 60 + +s + (f ? +`0.${f}` : 0);

// Qt's engine has no String.matchAll.
function all(re, text) {
    const found = [];
    re.lastIndex = 0;
    for (let m = re.exec(text); m; m = re.exec(text)) found.push(m);
    return found;
}

function finish(lines) {
    lines.sort((a, b) => a.time - b.time);
    return lines.map((line, i) => {
        const next = lines[i + 1]?.time ?? line.time + 8;
        const end = Math.min(line.end ?? next, next > line.time ? next : Infinity);
        const words = line.words?.length ? line.words.map((w, k) => ({ text: w.text, start: w.start, end: w.end ?? line.words[k + 1]?.start ?? end })) : null;
        return { time: line.time, end, text: line.text, words };
    });
}

// LRC, with several stamps per line, [offset:ms] and <mm:ss.xx> word stamps.
export function parseLrc(source) {
    const lines = [];
    const shift = -(Number(source.match(/^\[offset:\s*([+-]?\d+)\s*\]/im)?.[1] ?? 0)) / 1000;
    for (const raw of source.split(/\r?\n/)) {
        const stamps = all(STAMP, raw);
        if (!stamps.length) continue;
        const rest = raw.replace(STAMP, ""), words = [];
        for (const m of all(/<(\d+):(\d{1,2})(?:[.:](\d{1,3}))?>([^<]*)/g, rest)) {
            const start = seconds(m[1], m[2], m[3]) + shift;
            if (words.length && words[words.length - 1].end === undefined) words[words.length - 1].end = start;
            if (m[4].trim()) words.push({ text: m[4].trim(), start });
        }
        const text = rest.replace(/<[\d:.]+>/g, "").replace(/\s+/g, " ").trim();
        const first = seconds(stamps[0][1], stamps[0][2], stamps[0][3]) + shift;
        for (const s of stamps) {
            const time = seconds(s[1], s[2], s[3]) + shift, by = time - first;
            lines.push({ time, text, words: words.map(w => ({ text: w.text, start: w.start + by, end: w.end === undefined ? undefined : w.end + by })) });
        }
    }
    return finish(lines);
}

function scalar(v) {
    const s = v.trim();
    if (s.startsWith("'")) return s.slice(1, -1).replace(/''/g, "'");
    if (s.startsWith('"')) { try { return JSON.parse(s); } catch (e) { return s.slice(1, -1); } }
    return s;
}
// LRCLIB's "lyricsfile", a fixed YAML layout with word times.
export function parseLyricsFile(source) {
    const lines = [];
    let line = null, word = null, inside = false;
    for (const raw of source.split(/\r?\n/)) {
        if (/^\S/.test(raw) && !raw.startsWith("- ")) { inside = /^lines:\s*$/.test(raw); continue; }
        if (!inside) continue;
        const m = raw.match(/^(\s*)(- )?(\w+):\s?(.*)$/);
        if (!m) continue;
        const deep = m[1].length + (m[2] ? 2 : 0) > 2;
        if (m[2] && !deep) { line = { words: [] }; word = null; lines.push(line); }
        if (m[2] && deep) { word = {}; line?.words.push(word); }
        const target = deep ? word : line;
        if (!target) continue;
        if (m[3] === "text") { target.text = scalar(m[4]); target.glued = deep && !/\s$/.test(target.text); }
        if (m[3] === "start_ms") target[deep ? "start" : "time"] = +m[4] / 1000;
        if (m[3] === "end_ms") target.end = +m[4] / 1000;
    }
    for (const l of lines) {
        // Syllables of one word have no space between them; they are drawn as one word.
        const joined = [];
        for (const w of l.words.filter(w => Number.isFinite(w.start) && w.text)) {
            const last = joined[joined.length - 1];
            if (last?.glued) { last.text += w.text.trim(); last.end = w.end; last.glued = w.glued; }
            else if (w.text.trim()) joined.push({ text: w.text.trim(), start: w.start, end: w.end, glued: w.glued });
        }
        l.words = joined;
        l.text = (l.text ?? "").trim();
    }
    return finish(lines.filter(l => Number.isFinite(l.time)));
}

// Index of the line being sung, or -1 before the first.
export function lineAt(lines, t) {
    let lo = 0, hi = lines.length - 1, at = -1;
    while (lo <= hi) {
        const mid = (lo + hi) >> 1;
        if (lines[mid].time <= t) { at = mid; lo = mid + 1; } else hi = mid - 1;
    }
    return at;
}
// Seconds until something on screen changes, so nobody has to poll.
export function nextChange(lines, t) {
    const i = lineAt(lines, t);
    const times = [lines[i + 1]?.time];
    if (i >= 0) for (const w of lines[i].words ?? []) times.push(w.start, w.end);
    const later = times.filter(x => x !== undefined && x > t + 0.001);
    return later.length ? Math.min(...later) - t : null;
}
// The best entry of an LRCLIB search: right length, then word times, then line times.
export function choose(results, duration) {
    const close = r => !duration || Math.abs(r.duration - duration) <= 4;
    const worth = r => (r.hasWordSync && r.lyricsfile ? 2 : r.syncedLyrics ? 1 : 0);
    return results.filter(r => close(r) && worth(r)).sort((a, b) => worth(b) - worth(a) || Math.abs(a.duration - duration) - Math.abs(b.duration - duration))[0] ?? null;
}
export function fromEntry(entry) {
    const words = entry?.hasWordSync && entry.lyricsfile ? parseLyricsFile(entry.lyricsfile) : [];
    return words.length ? words : parseLrc(entry?.syncedLyrics ?? "");
}
