// Turns raw readings into icon names. Pure JS, tested in tests/status.test.mjs.
export function batteryIcon(percent, charging, low) {
    if (charging) return "batteryCharging";
    if (percent <= low) return "batteryWarning";
    return percent > 85 ? "batteryFull" : percent > 60 ? "batteryHigh" : percent > 35 ? "batteryMedium" : "batteryLow";
}
export function wifiIcon(signal) {
    return signal > 0.66 ? "wifiHigh" : signal > 0.33 ? "wifiMedium" : signal > 0 ? "wifiLow" : "wifiNone";
}
export function volumeIcon(percent, muted) {
    return muted ? "speakerSlash" : percent > 50 ? "speakerHigh" : percent > 0 ? "speakerLow" : "speakerNone";
}
