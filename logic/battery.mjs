// When to warn about the battery. Pure JS, tested in tests/battery.test.mjs.
export const CRITICAL = 5;

// 0 is fine, 1 is low, 2 is almost empty. Plugged in is always fine, whatever the percentage says.
export function level(onBattery, percent, low) {
    if (!onBattery) return 0;
    return percent <= CRITICAL ? 2 : percent <= low ? 1 : 0;
}
// `told` is the worst level already warned about. A reading that wavers around the limit says nothing twice;
// only the charger starts over. Returns { told, warn }, where warn is the level to speak of, or 0.
export function next(told, onBattery, now) {
    if (!onBattery) return { told: 0, warn: 0 };
    return now > told ? { told: now, warn: now } : { told, warn: 0 };
}
