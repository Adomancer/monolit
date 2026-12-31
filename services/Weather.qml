pragma Singleton
import QtQuick
import Quickshell

// Open-Meteo, for the place typed by the user. Only fetched when something shows it.
Singleton {
    id: root
    readonly property string place: Config.values["weather.place"]
    property var readNow: null   // in Celsius
    property var readDays: []
    readonly property bool fahrenheit: Config.values["weather.unit"] === "fahrenheit"
    function degrees(c: real): int { return Math.round(fahrenheit ? c * 1.8 + 32 : c); }
    readonly property var now: readNow && { temperature: degrees(readNow.temperature), code: readNow.code }
    readonly property var days: readDays.map(d => ({ date: d.date, code: d.code, max: degrees(d.max), min: degrees(d.min) }))
    property string shownPlace
    property string problem      // "", "unknownPlace" or "offline"
    property double fetchedAt: 0
    onPlaceChanged: { fetchedAt = 0; readNow = null; readDays = []; problem = ""; }

    function get(url: string, done: var): void {
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE) return;
            try { if (request.status === 200) return done(JSON.parse(request.responseText)); } catch (e) { console.warn("weather:", e); }
            root.problem = "offline";
            root.fetchedAt = 0;
        };
        request.open("GET", url);
        request.send();
    }
    function refresh(): void {
        if (!place || Date.now() - fetchedAt < 30 * 60000) return;
        const asked = place;
        fetchedAt = Date.now();
        get(`https://geocoding-api.open-meteo.com/v1/search?count=1&name=${encodeURIComponent(asked)}`, found => {
            const spot = found.results?.[0];
            if (asked !== root.place) return;
            if (!spot) { root.problem = "unknownPlace"; return; }
            get(`https://api.open-meteo.com/v1/forecast?latitude=${spot.latitude}&longitude=${spot.longitude}&current=temperature_2m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=4`, w => {
                if (asked !== root.place) return;
                root.problem = "";
                root.shownPlace = spot.name;
                root.readNow = { temperature: w.current.temperature_2m, code: w.current.weather_code };
                root.readDays = w.daily.time.slice(1).map((t, i) => ({ date: new Date(`${t}T12:00`), code: w.daily.weather_code[i + 1], max: w.daily.temperature_2m_max[i + 1], min: w.daily.temperature_2m_min[i + 1] }));
            });
        });
    }
}
