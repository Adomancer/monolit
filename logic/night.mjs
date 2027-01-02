// When the night light is on. Pure JS, tested in tests/night.test.mjs.
// `from` and `to` are minutes after midnight. `hand` is the last choice made by hand: { on, at, key }.
export const inside = (minute, from, to) => from < to ? minute >= from && minute < to : from > to && (minute >= from || minute < to);
export const key = plan => plan.schedule ? `${plan.from}-${plan.to}` : "";

// The last moment, up to now, at which the schedule turned the light on or off.
export function lastEdge(now, plan) {
    let last = 0;
    for (const back of [0, 1]) for (const m of [plan.from, plan.to]) {
        const t = new Date(now.getFullYear(), now.getMonth(), now.getDate() - back, Math.floor(m / 60), m % 60).getTime();
        if (t <= now.getTime()) last = Math.max(last, t);
    }
    return last;
}
// A choice by hand holds until the schedule's next turn. Another schedule starts afresh.
export function isOn(now, hand, plan) {
    if (!plan.schedule || hand.key === key(plan) && hand.at >= lastEdge(now, plan)) return hand.on;
    return inside(now.getHours() * 60 + now.getMinutes(), plan.from, plan.to);
}
export function parse(text) {
    try {
        const r = JSON.parse(text);
        if (typeof r.on === "boolean" && Number.isFinite(r.at) && typeof r.key === "string") return { on: r.on, at: r.at, key: r.key };
    } catch (e) {}
    return { on: false, at: 0, key: "" };
}
