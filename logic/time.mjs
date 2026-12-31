// Pure JS, tested in tests/panels.test.mjs.
export function clock(seconds) {
    const s = Math.max(0, Math.floor(seconds || 0)), h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60;
    const two = n => String(n).padStart(2, "0");
    return h ? `${h}:${two(m)}:${two(s % 60)}` : `${m}:${two(s % 60)}`;
}
// An i18n key and its number.
export function ago(ms) {
    const min = Math.floor(ms / 60000);
    if (min < 1) return ["time.now"];
    if (min < 60) return ["time.minutes", min];
    return min < 1440 ? ["time.hours", Math.floor(min / 60)] : ["time.days", Math.floor(min / 1440)];
}
