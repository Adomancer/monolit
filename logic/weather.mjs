// WMO weather codes. Pure JS, tested in tests/panels.test.mjs.
export function describe(code) {
    if (code === 0) return { icon: "sun", text: "weather.clear" };
    if (code <= 2) return { icon: "cloudSun", text: "weather.partly" };
    if (code === 3) return { icon: "cloud", text: "weather.cloudy" };
    if (code === 45 || code === 48) return { icon: "cloudFog", text: "weather.fog" };
    if ((code >= 71 && code <= 77) || code === 85 || code === 86) return { icon: "cloudSnow", text: "weather.snow" };
    if (code >= 95) return { icon: "cloudLightning", text: "weather.storm" };
    return { icon: "cloudRain", text: code >= 51 && code <= 57 ? "weather.drizzle" : "weather.rain" };
}
