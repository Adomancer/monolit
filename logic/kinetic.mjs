// What moves in the animated lyrics: words grouped into blocks and phrases, a wall of blocks that make room for each
// other, and springs. Everything follows the time of the song. Pure JS, tested in tests/kinetic.test.mjs.

// Without word times: seconds between words
export const STEP = 0.09;
// A phrase appears this much before it is sung, so it has landed on the beat
export const EARLY = 0.1;
const MAX_ROWS = 5;
// Room at both ends of a block, in font sizes, and the part of a row that is left over for stretching
export const PAD = 0.32;
export const SLACK = 0.16;

const clamp = v => Math.max(0, Math.min(1, v));

// One step of a damped spring, solved exactly: any frame rate gives the same movement, and it may be redirected midway.
export function spring(s, target, dt, omega, zeta) {
    const x = s.x - target, z = Math.min(zeta, 0.999);
    const wd = omega * Math.sqrt(1 - z * z), decay = Math.exp(-z * omega * dt);
    const b = (s.v + z * omega * x) / wd, c = Math.cos(wd * dt), n = Math.sin(wd * dt);
    const nx = decay * (x * c + b * n);
    const nv = decay * (b * wd * c - x * wd * n) - z * omega * nx;
    return Math.abs(nx) < 0.0008 && Math.abs(nv) < 0.02 ? { x: target, v: 0 } : { x: target + nx, v: nv };
}

// Pieces [{ time, end, text }] of a line. Without word times they follow each other quickly from its start;
// the real times are not guessed.
export function pieces(line) {
    if (line && line.words && line.words.length > 0)
        return line.words;
    const text = String(line && line.text || "").trim() || "♪";
    // Scripts without spaces are cut every two letters
    const parts = /\s/.test(text) || !/[\u3040-\u30ff\u3400-\u9fff\u0e00-\u0e7f]/.test(text) ? text.match(/\S+\s*/g) : Array.from(text).reduce((out, c, i) => {
        i % 2 ? out[out.length - 1] += c : out.push(c);
        return out;
    }, []);
    const start = line && line.time || 0;
    return parts.map((p, i) => ({ time: start + i * STEP, end: start + (i + 4) * STEP, text: p }));
}

// A word in pieces ("don" + "'t ") stays on one row; without any space it may break anywhere
export function groups(words) {
    const spaced = words.some((w, i) => i < words.length - 1 && /\s$/.test(w.text));
    const out = [];
    words.forEach((w, i) => {
        if (i === 0 || !spaced || /\s$/.test(words[i - 1].text))
            out.push([i]);
        else
            out[out.length - 1].push(i);
    });
    return out;
}

// Cuts sizes into count consecutive parts with the widest as narrow as possible: the first index of each part
function split(sizes, count) {
    const n = sizes.length;
    const sum = [0];
    sizes.forEach(s => sum.push(sum[sum.length - 1] + s));
    let best = sum.map(s => ({ cost: s, cuts: [0] }));
    for (let k = 2; k <= count; k++) {
        const next = [];
        for (let end = k; end <= n; end++) {
            for (let cut = k - 1; cut < end; cut++) {
                const cost = Math.max(best[cut].cost, sum[end] - sum[cut]);
                if (!next[end] || cost < next[end].cost)
                    next[end] = { cost, cuts: best[cut].cuts.concat([cut]) };
            }
        }
        best = next;
    }
    return best[n].cuts;
}

// Blocks: whole words [{ time, end, text, parts }]. Scripts without spaces are joined into blocks of a few letters.
export function units(words) {
    const spaced = words.some((w, i) => i < words.length - 1 && /\s$/.test(w.text));
    const out = [];
    groups(words).forEach(g => {
        const parts = g.map(i => words[i]), last = out[out.length - 1];
        if (!spaced && last && last.text.length < 3) {
            last.parts = last.parts.concat(parts);
            last.text += parts.map(p => p.text).join("");
        } else
            out.push({ time: parts[0].time, end: 0, text: parts.map(p => p.text).join(""), parts });
    });
    return out.map(u => ({ time: u.time, end: Math.max(...u.parts.map(p => p.end)), text: u.text.trim(), parts: u.parts }));
}

// How much of a block has been sung, 0..1: its pieces count by their letters
export function progress(unit, t) {
    let done = 0, all = 0;
    for (const p of unit.parts) {
        const size = Math.max(1, p.text.trim().length);
        all += size;
        done += size * (t <= p.time ? 0 : p.end <= p.time ? 1 : clamp((t - p.time) / (p.end - p.time)));
    }
    return all ? done / all : 0;
}

// How strongly a block pushes: at once when it is sung, and more the longer the note is held
export function push(unit, t) {
    return t < unit.time || t >= unit.end ? 0 : 0.6 + 0.4 * clamp((t - unit.time) / 1.2);
}

// The rows of a wall. widths are at font size 1. { size, rows: [{ from, to }], tall }
export function plan(widths, width, height, gap, max) {
    if (!widths.length) return { size: 1, rows: [], tall: 0 };
    let best = null;
    for (let count = 1; count <= Math.min(MAX_ROWS, widths.length); count++) {
        const cuts = split(widths.map(w => w + PAD * 2), count);
        const rows = cuts.map((from, r) => ({ from, to: r + 1 < cuts.length ? cuts[r + 1] : widths.length }));
        const room = (height - gap * (count - 1)) / count;
        let size = Math.min(max, room * 0.6);
        for (const r of rows) {
            let sum = 0;
            for (let i = r.from; i < r.to; i++) sum += widths[i] + PAD * 2;
            size = Math.min(size, (width * (1 - SLACK) - gap * (r.to - r.from - 1)) / sum);
        }
        if (!best || size > best.size * 1.02)
            best = { size, rows, tall: Math.min(room, size * 1.9) * count + gap * (count - 1) };
    }
    best.size = Math.max(1, best.size);
    return best;
}

// Where the blocks are when each pushes with `force`: rows always fill the width, and together always `tall`
export function flex(wall, widths, force, width, gap) {
    const pushOf = r => {
        let most = 0;
        for (let i = r.from; i < r.to; i++) most = Math.max(most, force[i]);
        return 1 + 0.34 * most;
    };
    const shares = wall.rows.map(pushOf), total = shares.reduce((s, v) => s + v, 0);
    const room = wall.tall - gap * (wall.rows.length - 1), out = [];
    let y = 0;
    wall.rows.forEach((r, n) => {
        const h = room * shares[n] / total;
        let sum = 0, all = 0;
        for (let i = r.from; i < r.to; i++) {
            sum += (widths[i] + PAD * 2) * wall.size;
            all += Math.max(0, force[i]);
        }
        const slack = width - gap * (r.to - r.from - 1) - sum, taken = Math.min(1, all) * 0.9;
        let x = 0;
        for (let i = r.from; i < r.to; i++) {
            const base = (widths[i] + PAD * 2) * wall.size;
            const w = base + slack * (base / sum * (1 - taken) + (all > 0 ? Math.max(0, force[i]) / all * taken : 0));
            out[i] = { x, y, w, h };
            x += w + gap;
        }
        y += h + gap;
    });
    return out;
}

// One or two words at a time: [{ show, time, end, text }]. Short or quick words share a phrase.
export function phrases(words) {
    const out = [];
    units(words).forEach(u => {
        const last = out[out.length - 1];
        const both = last ? last.text.length + 1 + u.text.length : 0;
        const quick = last && u.time - last.time < 0.34;
        if (last && last.count < 3 && (quick && both <= 14 || last.count < 2 && both <= 8)) {
            last.text += " " + u.text;
            last.end = Math.max(last.end, u.end);
            last.count++;
        } else
            out.push({ show: u.time - EARLY, time: u.time, end: u.end, text: u.text, count: 1 });
    });
    out.forEach((p, i) => { if (i + 1 < out.length) p.end = out[i + 1].show; });
    return out;
}

// The pile: how much of the height a slab has, by its distance from the line being sung (older ones are negative).
// The shares of all slabs add up to 1, also halfway between two lines.
const SHARES = [0.6, 0.25, 0.15];
export function share(d) {
    const at = n => n < 0 || n >= SHARES.length ? 0 : SHARES[n];
    const low = Math.floor(-d), f = -d - low;
    return at(low) * (1 - f) + at(low + 1) * f;
}
