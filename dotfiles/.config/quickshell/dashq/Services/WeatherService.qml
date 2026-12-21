pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Common"

Singleton {
    id: root

    property bool loaded: false
    property bool loading: false
    property string errorText: ""

    property double latitude: 0
    property double longitude: 0
    property bool hasCoords: false
    property string timezone: ""
    property string city: ""
    property string regionName: ""
    property string country: ""
    property string locationName: ""

    property double temp: 0
    property double feelsLike: 0
    property double precipAmt: 0
    property int nowPop: 0
    property int weatherCode: -1
    property bool isDay: true
    property string condition: ""
    property int humidity: 0
    property double windKmph: 0

    property double todayHigh: 0
    property double todayLow: 0
    property bool hasTodayHighLow: false
    property string sunrise: ""
    property string sunset: ""
    property double moonPhase: -1

    // Array of { date, dayLabel, dateLabel, isToday, code, max, min, pop, precip }
    property var dailyForecast: []

    property string updatedAt: ""

    readonly property bool showCity: !!(SettingsData.weather?.showCity ?? false)
    readonly property string unit: (SettingsData.weather?.unit ?? "C").toUpperCase() === "F" ? "F" : "C"
    readonly property string unitSuffix: unit === "F" ? "°F" : "°C"
    readonly property string precipUnit: unit === "F" ? "in" : "mm"
    readonly property int refreshMs: Math.max(5, SettingsData.weather?.refreshMinutes ?? 20) * 60 * 1000
    readonly property int dailyDays: 7

    // Colors from waybar-weather-widget/waybar/scripts/weather/weather_settings.jsonc
    readonly property string colorPrimary: "#5D8BBB"
    readonly property string colorDivider: "#24364D"
    readonly property var tempColors: ({
        very_cold: "#36A5CA",
        cold: "#6DCEEB",
        chilly: "#BEEEB8",
        neutral: "#7FCF78",
        warm: "#F0E68C",
        hot: "#FF7979"
    })
    readonly property var popColors: ({
        low: "#EAD7FF",
        med: "#CFA7FF",
        high: "#BC85FF",
        vhigh: "#A855F7"
    })
    readonly property var weatherColors: ({
        clear_day: "#F8B471",
        clear_night: "#736FDF",
        partly_cloudy_day: "#FFC78F",
        partly_cloudy_night: "#8D8DE7",
        overcast: "#C2BFA5",
        fog: "#D3D8DF",
        drizzle: "#7FA3C9",
        rain: "#71B8FF",
        heavy_rain: "#47A3FF",
        freezing_rain: "#4FC0E0",
        snow: "#6DCEEB",
        heavy_snow: "#36A5CA",
        thunderstorm: "#BDB76B"
    })

    // WMO weather code table from waybar-weather-widget/waybar/scripts/weather/weather_icons.json
    readonly property var wmoMap: ({
        0:  { desc: "Clear sky",                    day: "󰖙", night: "󰖔", colorKey: "clear" },
        1:  { desc: "Mainly clear",                 day: "󰖙", night: "󰖔", colorKey: "clear" },
        2:  { desc: "Partly cloudy",                day: "󰖕", night: "󰼱", colorKey: "partly_cloudy" },
        3:  { desc: "Overcast",                     day: "󰖕", night: "󰼱", colorKey: "overcast" },
        45: { desc: "Fog",                          day: "󰖑", night: "󰖑", colorKey: "fog" },
        48: { desc: "Depositing rime fog",          day: "", night: "󰖑", colorKey: "fog" },
        51: { desc: "Light drizzle",                day: "", night: "", colorKey: "drizzle" },
        53: { desc: "Moderate drizzle",             day: "", night: "", colorKey: "drizzle" },
        55: { desc: "Dense drizzle",                day: "", night: "", colorKey: "drizzle" },
        56: { desc: "Light freezing drizzle",       day: "", night: "", colorKey: "drizzle" },
        57: { desc: "Dense freezing drizzle",       day: "ﭽ", night: "ﭽ", colorKey: "freezing_rain" },
        61: { desc: "Slight rain",                  day: "", night: "", colorKey: "rain" },
        63: { desc: "Moderate rain",                day: "󰖗", night: "󰖗", colorKey: "rain" },
        65: { desc: "Heavy rain",                   day: "󰖖", night: "󰖖", colorKey: "heavy_rain" },
        66: { desc: "Light freezing rain",          day: "󰼵", night: "󰙿", colorKey: "freezing_rain" },
        67: { desc: "Heavy freezing rain",          day: "󰙿", night: "󰙿", colorKey: "freezing_rain" },
        71: { desc: "Slight snow fall",             day: "󰼴", night: "", colorKey: "snow" },
        73: { desc: "Moderate snow fall",           day: "󰼴", night: "", colorKey: "snow" },
        75: { desc: "Heavy snow fall",              day: "󰼶", night: "󰼶", colorKey: "heavy_snow" },
        77: { desc: "Snow grains",                  day: "󰖘", night: "󰖘", colorKey: "heavy_snow" },
        80: { desc: "Slight rain showers",          day: "", night: "", colorKey: "rain" },
        81: { desc: "Moderate rain showers",        day: "", night: "", colorKey: "rain" },
        82: { desc: "Violent rain showers",         day: "", night: "", colorKey: "heavy_rain" },
        85: { desc: "Slight snow showers",          day: "", night: "", colorKey: "snow" },
        86: { desc: "Heavy snow showers",           day: "", night: "", colorKey: "heavy_snow" },
        95: { desc: "Thunderstorm",                 day: "", night: "", colorKey: "thunderstorm" },
        96: { desc: "Thunderstorm with slight hail", day: "", night: "", colorKey: "thunderstorm" },
        99: { desc: "Thunderstorm with heavy hail", day: "", night: "", colorKey: "thunderstorm" }
    })

    // UI Nerd Font icons from waybar-weather-widget/waybar/scripts/weather/ui_icons.json
    readonly property string sunriseIcon: ""
    readonly property string sunsetIcon: "󰖚"
    readonly property string calendarIcon: "󰨳"

    readonly property string displayTemp: loaded ? `${Math.round(temp)}${unitSuffix}` : ""
    readonly property string displayFeelsLike: loaded ? `${Math.round(feelsLike)}${unitSuffix}` : ""
    readonly property string displayHigh: hasTodayHighLow ? `${Math.round(todayHigh)}${unitSuffix}` : "—"
    readonly property string displayLow: hasTodayHighLow ? `${Math.round(todayLow)}${unitSuffix}` : "—"

    readonly property string displayLocation: {
        if (showCity && locationName)
            return locationName;
        if (showCity && city && country)
            return `${city}, ${country}`;
        if (showCity && city)
            return city;
        return country || timezone || "Unknown";
    }

    readonly property string icon: weatherIconFor(weatherCode, isDay)
    readonly property color iconColor: Qt.color(weatherColorFor(weatherCode, isDay))
    readonly property color tempColor: Qt.color(tempColorFor(temp))
    readonly property color highColor: Qt.color(tempColorFor(todayHigh))
    readonly property color lowColor: Qt.color(tempColorFor(todayLow))
    readonly property string nowPopIcon: popIconFor(nowPop)
    readonly property color nowPopColor: Qt.color(popColorFor(nowPop))

    readonly property string moonIcon: moonIconFor(moonPhase)
    readonly property string moonLabel: moonPhase >= 0 ? formatMoonPhase(moonPhase) : ""

    function weatherIconFor(code, dayFlag) {
        const entry = wmoMap[code];
        if (!entry) return "󰖕";
        return dayFlag ? entry.day : entry.night;
    }

    function weatherDescFor(code) {
        const entry = wmoMap[code];
        return entry ? entry.desc : "Unknown";
    }

    function weatherColorFor(code, dayFlag) {
        const entry = wmoMap[code];
        if (!entry) return colorPrimary;
        if (entry.colorKey === "clear")
            return dayFlag ? weatherColors.clear_day : weatherColors.clear_night;
        if (entry.colorKey === "partly_cloudy")
            return dayFlag ? weatherColors.partly_cloudy_day : weatherColors.partly_cloudy_night;
        return weatherColors[entry.colorKey] || colorPrimary;
    }

    function tempColorFor(t) {
        const month = new Date().getMonth() + 1;
        let veryColdC = 5;
        if (month >= 5 && month <= 9) veryColdC = 10;
        else if (month === 3 || month === 4 || month === 10) veryColdC = 8;

        if (unit === "C") {
            if (t < veryColdC) return tempColors.very_cold;
            if (t < 18) return tempColors.cold;
            if (t < 19) return tempColors.chilly;
            if (t < 24) return tempColors.neutral;
            if (t < 29) return tempColors.warm;
            return tempColors.hot;
        } else {
            const veryColdF = Math.round(veryColdC * 9 / 5 + 32);
            if (t < veryColdF) return tempColors.very_cold;
            if (t < 65) return tempColors.cold;
            if (t < 66) return tempColors.chilly;
            if (t < 76) return tempColors.neutral;
            if (t < 85) return tempColors.warm;
            return tempColors.hot;
        }
    }

    function popColorFor(pop) {
        const p = Math.max(0, Math.min(100, Math.round(pop)));
        if (p < 30) return popColors.low;
        if (p < 60) return popColors.med;
        if (p < 80) return popColors.high;
        return popColors.vhigh;
    }

    function popIconFor(pop) {
        return pop >= 60 ? "" : "";
    }

    function calculateMoonPhase(dateStr) {
        const parts = String(dateStr).split("-");
        if (parts.length !== 3) return -1;
        const targetMs = Date.UTC(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10));
        const knownNewMoonMs = Date.UTC(2000, 0, 6, 18, 14, 0);
        const lunarCycle = 29.530588861;
        const daysSince = (targetMs - knownNewMoonMs) / 86400000.0;
        let phase = ((daysSince % lunarCycle) + lunarCycle) % lunarCycle / lunarCycle;
        return phase % 1.0;
    }

    function moonPhaseName(phase) {
        if (phase < 0.0625 || phase >= 0.9375) return "New Moon";
        if (phase < 0.1875) return "Waxing Crescent";
        if (phase < 0.3125) return "First Quarter";
        if (phase < 0.4375) return "Waxing Gibbous";
        if (phase < 0.5625) return "Full Moon";
        if (phase < 0.6875) return "Waning Gibbous";
        if (phase < 0.8125) return "Last Quarter";
        return "Waning Crescent";
    }

    function moonIconFor(phase) {
        if (phase < 0) return "󰽤";
        if (phase < 0.0625 || phase >= 0.9375) return "󰽤";
        if (phase < 0.1875) return "󰽧";
        if (phase < 0.3125) return "󰽡";
        if (phase < 0.4375) return "󰽨";
        if (phase < 0.5625) return "󰽢";
        if (phase < 0.6875) return "󰽦";
        if (phase < 0.8125) return "󰽣";
        return "󰽥";
    }

    function formatMoonPhase(phase) {
        const pct = Math.round(phase * 100);
        return `${pct}% (${moonPhaseName(phase)})`;
    }

    function formatShortTime(isoStr) {
        if (!isoStr) return "—";
        const idx = isoStr.indexOf("T");
        if (idx === -1) return isoStr.slice(0, 5);
        return isoStr.slice(idx + 1, idx + 6);
    }

    function buildForecastUrl() {
        const tempUnit = unit === "F" ? "fahrenheit" : "celsius";
        const pUnit = unit === "F" ? "inch" : "mm";
        return "https://api.open-meteo.com/v1/forecast"
            + `?latitude=${latitude}`
            + `&longitude=${longitude}`
            + "&current=temperature_2m,apparent_temperature,is_day,precipitation,weather_code,relative_humidity_2m,wind_speed_10m"
            + "&hourly=precipitation_probability"
            + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,sunrise,sunset"
            + `&temperature_unit=${tempUnit}`
            + `&precipitation_unit=${pUnit}`
            + "&timezone=auto"
            + `&forecast_days=${dailyDays}`;
    }

    function refresh() {
        if (geoProc.running || weatherProc.running)
            return;
        loading = true;
        errorText = "";
        geoProc.running = true;
    }

    function parseGeo(rawText) {
        if (!rawText || !rawText.trim()) {
            loading = false;
            errorText = "Geo unavailable";
            return;
        }
        try {
            const data = JSON.parse(rawText);
            if (typeof data.lat !== "number" || typeof data.lon !== "number") {
                loading = false;
                errorText = "Geo error";
                return;
            }
            latitude = data.lat;
            longitude = data.lon;
            city = String(data.city ?? "");
            regionName = String(data.regionName ?? "");
            country = String(data.country ?? "");
            const parts = [city, regionName, country].filter(Boolean);
            locationName = parts.join(", ");
            hasCoords = true;
            weatherProc.command = ["curl", "-fsS", "--max-time", "10", buildForecastUrl()];
            weatherProc.running = true;
        } catch (e) {
            loading = false;
            errorText = "Geo parse error";
            console.warn("dashq WeatherService geo:", e);
        }
    }

    function parseWeather(rawText) {
        loading = false;
        if (!rawText || !rawText.trim()) {
            errorText = "Unavailable";
            return;
        }
        try {
            const data = JSON.parse(rawText);
            const cur = data?.current;
            const daily = data?.daily;
            if (!cur || !daily || !Array.isArray(daily.time)) {
                errorText = "Invalid response";
                return;
            }

            timezone = String(data.timezone ?? "");
            weatherCode = parseInt(cur.weather_code, 10);
            isDay = parseInt(cur.is_day, 10) !== 0;
            temp = Number(cur.temperature_2m ?? 0);
            feelsLike = Number(cur.apparent_temperature ?? temp);
            precipAmt = Number(cur.precipitation ?? 0);
            humidity = Math.round(Number(cur.relative_humidity_2m ?? 0));
            windKmph = Number(cur.wind_speed_10m ?? 0);
            condition = weatherDescFor(weatherCode);

            // Current hour precipitation probability
            let popNow = null;
            const hourlyTimes = data?.hourly?.time;
            const hourlyPops = data?.hourly?.precipitation_probability;
            if (Array.isArray(hourlyTimes) && Array.isArray(hourlyPops) && cur.time) {
                const curHourPrefix = String(cur.time).slice(0, 13);
                for (let i = 0; i < hourlyTimes.length; i++) {
                    if (String(hourlyTimes[i]).slice(0, 13) === curHourPrefix) {
                        popNow = Math.round(Number(hourlyPops[i] ?? 0));
                        break;
                    }
                }
            }
            if (popNow === null && Array.isArray(daily.precipitation_probability_max) && daily.precipitation_probability_max.length > 0) {
                popNow = Math.round(Number(daily.precipitation_probability_max[0] ?? 0));
            }
            nowPop = popNow !== null ? Math.max(0, Math.min(100, popNow)) : 0;

            const todayStr = String(cur.time ?? "").slice(0, 10);
            const dayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
            const days = [];
            const count = Math.min(dailyDays, daily.time.length);
            for (let i = 0; i < count; i++) {
                const dStr = String(daily.time[i]);
                const p = dStr.split("-");
                const yr = parseInt(p[0], 10);
                const mo = parseInt(p[1], 10);
                const dy = parseInt(p[2], 10);
                const dt = new Date(yr, mo - 1, dy);
                const isToday = dStr === todayStr;
                const mm = String(mo).padStart(2, "0");
                const dd = String(dy).padStart(2, "0");
                days.push({
                    date: dStr,
                    isToday: isToday,
                    dayLabel: isToday ? "Today" : dayNames[dt.getDay()],
                    dateLabel: `${mm}/${dd}`,
                    code: parseInt(daily.weather_code?.[i] ?? 0, 10),
                    max: Number(daily.temperature_2m_max?.[i] ?? 0),
                    min: Number(daily.temperature_2m_min?.[i] ?? 0),
                    pop: Math.max(0, Math.min(100, Math.round(Number(daily.precipitation_probability_max?.[i] ?? 0)))),
                    precip: Number(daily.precipitation_sum?.[i] ?? 0)
                });
            }
            dailyForecast = days;

            if (days.length > 0) {
                todayHigh = days[0].max;
                todayLow = days[0].min;
                hasTodayHighLow = true;
                sunrise = formatShortTime(daily.sunrise?.[0]);
                sunset = formatShortTime(daily.sunset?.[0]);
                moonPhase = calculateMoonPhase(days[0].date);
            } else {
                hasTodayHighLow = false;
                sunrise = "";
                sunset = "";
                moonPhase = -1;
            }

            updatedAt = Qt.formatDateTime(new Date(), "HH:mm");
            errorText = "";
            loaded = true;
        } catch (e) {
            errorText = "Parse error";
            console.warn("dashq WeatherService:", e);
        }
    }

    onUnitChanged: {
        if (hasCoords) {
            loading = true;
            weatherProc.command = ["curl", "-fsS", "--max-time", "10", buildForecastUrl()];
            weatherProc.running = true;
        }
    }

    Process {
        id: geoProc
        command: ["curl", "-fsS", "--max-time", "8", "http://ip-api.com/json/?fields=lat,lon,city,regionName,country"]
        stdout: StdioCollector {
            onStreamFinished: root.parseGeo(text)
        }
        onExited: (exitCode) => {
            if (exitCode !== 0 && root.loading) {
                root.loading = false;
                root.errorText = "Offline";
            }
        }
    }

    Process {
        id: weatherProc
        command: []
        stdout: StdioCollector {
            onStreamFinished: root.parseWeather(text)
        }
        onExited: (exitCode) => {
            if (exitCode !== 0 && root.loading) {
                root.loading = false;
                root.errorText = "Offline";
            }
        }
    }

    Timer {
        interval: root.refreshMs
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
