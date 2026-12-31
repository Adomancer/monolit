// Lyrics, brought over from me-shell: guesses artist and title from what the player says, picks the matching result of
// lrclib and NetEase, reads LRC, YRC and lyricsfile (word times), and lines the times of two sources up.
//
// A line is { time (seconds), text } and, when it has word times, also { end, words: [{ time, end, text }] }.
// The space between words belongs to the text of the word before it.
// Pure JS, tested in tests/lyrics.test.mjs.

// Anything longer is a compilation or a podcast; nobody has lyrics for it.
export const MAX_LENGTH = 900;
// Seconds two lengths may differ and still be one recording. Music videos have an intro and an outro.
const TOLERANCE = 30;
const TOLERANCE_LOOSE = 4;
const TOLERANCE_CHECKED = 150;

// Trimmings that are not part of a title
const NOISE = /\b(official|officiel|video|videoclip|clip|lyrics?|lirik|audio|visuali[sz]er|mv|m\/v|hd|hq|4k|uhd|remaster(ed)?|explicit|karaoke|teks|sub indo|terjemahan|color coded|premiere|full version)\b/i;

function squash(s) {
    return s.replace(/\s+/g, " ").trim();
}

export function cleanTitle(title) {
    let s = String(title || "").replace(/（/g, "(").replace(/）/g, ")");
    // Brackets around trimmings or a guest
    s = s.replace(/[(\[【「『][^()\[\]【】「」『』]*[)\]】」』]/g, m => NOISE.test(m) || /\b(feat|ft|featuring|prod)\b/i.test(m) ? " " : m);
    s = s.replace(/\s(feat|ft|featuring)\.?\s.*?(?=\s[-–—]\s|$)/i, " ");
    // "Title | channel", "Title // live session"
    s = s.split(/\s+(?:\||\/\/|•)\s*/)[0];
    // "Title - Remastered 2011", "Artist - Title Official Video"
    const parts = s.split(/\s[-–—]\s/);
    while (parts.length > 1 && /^(\d{4}\s)?(official|remaster(ed)?|lyrics?|lirik|audio|video|radio edit|single version|live)\b/i.test(parts[parts.length - 1].trim()))
        parts.pop();
    s = parts.join(" - ");
    s = s.replace(/\s(official\s+)?(music\s+|lyrics?\s+)?(video|audio|mv)(\s+(clip|hd|hq|4k))*\s*$/i, " ");
    s = s.replace(/\s(official|lyrics?|lirik|hd|hq|4k)\s*$/i, " ");
    // Emoji
    s = s.replace(/[\u2600-\u27bf\ufe0f\u200d]|[\ud83c-\ud83e][\udc00-\udfff]/g, " ");
    s = squash(s.replace(/^["'“”]+|["'“”]+$/g, ""));
    return s || squash(String(title || ""));
}

export function cleanArtist(artist) {
    // Members in brackets go too; "(G)I-DLE", which starts with one, stays
    const s = String(artist || "").replace(/（/g, "(").replace(/）/g, ")").replace(/(\S)\s*\([^()]*\)/g, "$1 ").replace(/\s[-–—]\sTopic$/i, "").replace(/\s*VEVO$/i, "").replace(/\s+(official|channel|music|tv)(\s+(channel|music|tv))?$/i, "");
    // "A, B & C": lrclib usually has only the first
    return squash(s.split(/\s*(?:,|;|×|\sfeat\.?\s|\sft\.?\s)\s*/i)[0]) || squash(String(artist || ""));
}

// What to search for, likeliest first: { artist, title } or { q, title, loose: true }
export function queries(artist, title) {
    let t = cleanTitle(title);
    const a = cleanArtist(artist);
    // "Title / X", as Japanese titles go: X is the channel itself (THE FIRST TAKE) or the artist
    const slash = t.match(/^(.+?)\s+\/\s+([^\/]+)$/);
    const tail = slash ? slash[2].trim() : "";
    const channel = tail !== "" && key(tail) === key(artist);
    if (channel)
        t = slash[1].trim();
    const out = [];
    const add = (x, y) => {
        if (x && y && !out.some(o => o.artist === x && o.title === y))
            out.push({ artist: x, title: y });
    };
    const cut = t.search(/\s[-–—]\s/);
    // Japanese channels: "Artist「Title」"
    const quoted = t.match(/^([^「『]*)[「『]([^」』]+)[」』]/);
    if (quoted)
        add(cleanArtist(quoted[1].trim() || artist), quoted[2].trim());
    if (cut > 0) {
        const left = t.slice(0, cut).trim();
        const right = cleanTitle(t.slice(cut + 3));
        // A title that starts with its own artist need not be tried the other way round
        const own = key(left) === key(a);
        // Channels such as THE FIRST TAKE record songs anew: that recording comes first. A free search, because
        // lrclib spells it in many ways ("Title - Revenge THE FIRST TAKE"); the length has to fit.
        if (channel)
            out.push({ q: `${cleanArtist(left)} ${right} ${tail}`, title: right, loose: true });
        add(cleanArtist(left), right);
        if (!own)
            add(cleanArtist(right), left);
    } else {
        if (tail && !channel)
            add(cleanArtist(tail), slash[1].trim());
        add(a, t);
    }
    if (t)
        out.push({ q: t, title: cut > 0 ? "" : t, loose: true });
    return out;
}

// For comparing titles: no capitals, accents, spaces or punctuation
function key(s) {
    return String(s || "").normalize("NFKD").toLowerCase().replace(/[\u0300-\u036f]/g, "").replace(/[\s!-\/:-@\[-`{-~\u2010-\u201f\u2026\u00b4]+/g, "");
}

function sameTitle(a, b) {
    const x = key(a);
    const y = key(b);
    if (!x || !y)
        return false;
    return x === y || (Math.min(x.length, y.length) >= 4 && (x.includes(y) || y.includes(x)));
}

// The best lyrics of a search: { synced, plain, worded }, or null when nothing fits
export function pick(results, query, length) {
    const limit = query.loose ? TOLERANCE_LOOSE : TOLERANCE;
    // Without a length a free search cannot tell whether it is the same song
    if (!Array.isArray(results) || (query.loose && !(length > 0)))
        return null;
    const off = r => length > 0 ? Math.abs((r.duration || 0) - length) : 0;
    const fit = results.filter(r => r && (query.title ? sameTitle(r.trackName, query.title) : key(query.q).includes(key(r.trackName)) && key(query.q).includes(key(r.artistName))) && off(r) <= limit).sort((a, b) => off(a) - off(b) || a.id - b.id);
    // lrclib has word times of its own for some recordings
    const worded = fit.find(r => r.hasWordSync && r.lyricsfile && off(r) <= TOLERANCE_LOOSE);
    if (worded)
        return Object.assign(found(worded, worded.syncedLyrics || "", ""), { worded: worded.lyricsfile });
    const synced = fit.find(r => r.syncedLyrics);
    if (synced)
        return found(synced, synced.syncedLyrics, "");
    const plain = fit.find(r => r.plainLyrics);
    return plain ? found(plain, "", plain.plainLyrics) : null;
}

function found(r, synced, plain) {
    return { synced, plain, artist: r.artistName || "", title: r.trackName || "", length: r.duration || 0 };
}

// Exactly this song on NetEase, or null. Its search is loose and full of covers, so title and artist must be equal.
// length 0 = not known. checked = the text will be compared with other lyrics (align), so a video that is much longer
// than the album version is fine too.
export function pickSong(songs, artist, title, length, checked) {
    if (!Array.isArray(songs))
        return null;
    const want = key(cleanTitle(title));
    const by = key(cleanArtist(artist));
    const off = s => length > 0 ? Math.abs((s.dt || 0) / 1000 - length) : 0;
    const sings = s => (s.ar || []).some(a => key(a.name) === by || (a.alias || []).some(n => key(n) === by));
    const fit = songs.filter(s => s && want && by && key(cleanTitle(s.name)) === want && sings(s) && off(s) <= (checked ? TOLERANCE_CHECKED : TOLERANCE));
    return fit.sort((a, b) => off(a) - off(b))[0] || null;
}

// LRC -> lines in order
export function parse(lrc) {
    const out = [];
    let shift = 0;
    for (const raw of String(lrc || "").split(/\r?\n/)) {
        const offset = raw.match(/^\s*\[offset:\s*([+-]?\d+)\s*\]/i);
        if (offset) {
            // Positive = lyrics come earlier
            shift = Number(offset[1]) / 1000;
            continue;
        }
        const head = raw.match(/^\s*((?:\[\d+:\d+(?:[.:]\d+)?\]\s*)+)(.*)$/);
        if (!head)
            continue;
        const text = squash(head[2].replace(/<\d+:\d+(?:\.\d+)?>/g, ""));
        const words = stamped(head[2]);
        // Qt's engine has no String.matchAll
        const stamp = /\[(\d+):(\d+)(?:[.:](\d+))?\]/g;
        let m;
        while ((m = stamp.exec(head[1])) !== null)
            out.push({ time: Number(m[1]) * 60 + Number(m[2]) + Number("0." + (m[3] || "0")), text, words });
    }
    return out.sort((a, b) => a.time - b.time).map((l, i) => {
        const line = { time: Math.max(0, l.time - shift), text: l.text };
        // A line repeated at several times cannot reuse the word times
        if (l.words.length === 0 || Math.abs(l.words[0].time - l.time) > 3)
            return line;
        const next = i + 1 < out.length ? out[i + 1].time : Infinity;
        const last = l.words[l.words.length - 1];
        last.end = Math.max(last.time, Math.min(next, last.time + 1));
        return moved(Object.assign(line, { time: l.time, end: last.end, words: l.words }), -shift);
    });
}

// "<00:12.00> one <00:12.50> two" -> words; the end of the last one is not known yet
function stamped(s) {
    const stamp = /<(\d+):(\d+(?:\.\d+)?)>([^<]*)/g;
    const out = [];
    let m;
    while ((m = stamp.exec(s)) !== null) {
        const time = Number(m[1]) * 60 + Number(m[2]);
        if (out.length > 0 && out[out.length - 1].end < 0)
            out[out.length - 1].end = time;
        const text = squash(m[3]);
        if (text)
            out.push({ time, end: -1, text });
    }
    return out.map((w, i) => ({ time: w.time, end: w.end, text: i + 1 < out.length ? w.text + " " : w.text }));
}

function moved(line, by) {
    const at = t => Math.max(0, t + by);
    return {
        time: at(line.time),
        text: line.text,
        end: at(line.end),
        words: line.words.map(w => ({ time: at(w.time), end: at(w.end), text: w.text }))
    };
}

// NetEase's YRC: [start,length](start,length,0)word (start,length,0)word, in milliseconds from the start of the song
export function parseYrc(yrc) {
    const out = [];
    for (const raw of String(yrc || "").split(/\r?\n/)) {
        const head = raw.match(/^\s*\[(\d+),(\d+)\](.*)$/);
        if (!head)
            continue;
        const words = [];
        // Words may contain brackets; only brackets with three numbers separate them
        const parts = head[3].split(/\((\d+),(\d+),\d+\)/);
        for (let i = 1; i + 2 < parts.length; i += 3) {
            const time = Number(parts[i]) / 1000;
            const text = parts[i + 2].replace(/\s+/g, " ");
            if (text.trim())
                words.push({ time, end: time + Number(parts[i + 1]) / 1000, text });
            else if (words.length > 0 && text)
                words[words.length - 1].text = words[words.length - 1].text.trim() + " ";
        }
        if (words.length === 0)
            continue;
        words[words.length - 1].text = words[words.length - 1].text.trim();
        words[0].text = words[0].text.replace(/^\s+/, "");
        const text = words.map(w => w.text).join("");
        const start = Math.min(Number(head[1]) / 1000, words[0].time);
        if (!isCredit(text))
            out.push({ time: start, text, end: Math.max(...words.map(w => w.end)), words });
    }
    return out.sort((a, b) => a.time - b.time);
}

// "作词 : Name", "Produced by: Name": not part of the song
export function isCredit(text) {
    return /^[^:：]{0,12}[词詞曲编編制製混录錄母][^:：]{0,8}\s*[:：]/.test(text) || /^(written|composed|lyrics|music|produced|arranged|mixed|mastered)( by)?\s*[:：]/i.test(text);
}

function median(list) {
    const s = list.slice().sort((a, b) => a - b);
    return s.length > 0 ? s[s.length >> 1] : 0;
}

// An unmarked break between two lines gets an empty line, so the old one does not stay lit
export function withBreaks(lines) {
    const out = [];
    lines.forEach((l, i) => {
        out.push(l);
        if (l.words && l.text && i + 1 < lines.length && lines[i + 1].time - l.end > 6)
            out.push({ time: l.end + 1, text: "" });
    });
    return out;
}

// Lines with word times (worded), moved to fit the times of other lyrics of the same song (lines).
// keep = worded already fits the recording being played and is only checked. null = these are other lyrics after all.
// The shift is found per part, so a recording with an extra break in the middle still fits.
export function align(worded, lines, keep) {
    const near = [];
    let from = 0;
    const theirs = lines.map(l => key(l.text));
    worded.forEach((w, i) => {
        const k = key(w.text);
        if (!k)
            return;
        for (let j = from; j < theirs.length && j < from + 8; j++) {
            const o = theirs[j];
            if (o === k || (Math.min(o.length, k.length) >= 6 && (o.startsWith(k) || k.startsWith(o)))) {
                near.push({ i, by: lines[j].time - w.time });
                from = j + 1;
                break;
            }
        }
    });
    const filled = theirs.filter(k => k).length;
    if (near.length < Math.max(3, 0.4 * Math.min(worded.length, filled)))
        return null;
    if (keep)
        return withBreaks(worded);
    // The median of the lines around it: one line with a wrong time does not drag the words along
    const local = near.map((_, n) => median(near.slice(Math.max(0, n - 3), n + 4).map(o => o.by)));
    if (median(near.map((o, n) => Math.abs(o.by - local[n]))) > 0.6)
        return null;
    let n = 0;
    const out = worded.map((w, i) => {
        while (n + 1 < near.length && Math.abs(near[n + 1].i - i) <= Math.abs(near[n].i - i))
            n++;
        return moved(w, local[n]);
    });
    return withBreaks(out.sort((a, b) => a.time - b.time));
}

// How much of a word has been sung at t seconds, 0..1
export function sung(word, t) {
    return word.end > word.time ? Math.max(0, Math.min(1, (t - word.time) / (word.end - word.time))) : t >= word.time ? 1 : 0;
}

// The line being sung at t seconds, -1 = not yet
export function indexAt(lines, t) {
    let lo = 0;
    let hi = lines.length;
    while (lo < hi) {
        const mid = (lo + hi) >> 1;
        if (lines[mid].time <= t)
            lo = mid + 1;
        else
            hi = mid;
    }
    return lo - 1;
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
    for (const raw of String(source || "").split(/\r?\n/)) {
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
    return lines.filter(l => Number.isFinite(l.time)).sort((a, b) => a.time - b.time).map((l, i, all) => {
        // Syllables of one word have no space between them; the space goes with the word before it.
        const own = l.words.filter(w => Number.isFinite(w.start) && String(w.text || "").trim());
        const line = { time: l.time, text: squash(l.text || "") };
        if (own.length === 0)
            return line;
        const next = i + 1 < all.length ? all[i + 1].time : l.time + 8, last = Math.min(l.end === undefined ? next : l.end, next > l.time ? next : Infinity);
        const words = own.map((w, k) => ({ time: w.start, end: w.end === undefined ? (k + 1 < own.length ? own[k + 1].start : last) : w.end, text: squash(w.text) + (w.glued || k + 1 === own.length ? "" : " ") }));
        return Object.assign(line, { end: words[words.length - 1].end, words });
    });
}
