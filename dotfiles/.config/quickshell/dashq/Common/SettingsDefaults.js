.pragma library

var DENSITY_LEVELS = ["spacious", "comfortable", "compact", "dense"];

var DENSITY_PRESETS = {
    spacious: {
        barHeight: 42,
        outerMargin: 8,
        pillPadding: 14,
        pillSpacing: 8,
        innerSpacing: 8,
        widgetFontSize: 14,
        iconSize: 18
    },
    comfortable: {
        barHeight: 34,
        outerMargin: 6,
        pillPadding: 12,
        pillSpacing: 6,
        innerSpacing: 6,
        widgetFontSize: 13,
        iconSize: 15
    },
    compact: {
        barHeight: 32,
        outerMargin: 4,
        pillPadding: 10,
        pillSpacing: 5,
        innerSpacing: 5,
        widgetFontSize: 12,
        iconSize: 15
    },
    dense: {
        barHeight: 28,
        outerMargin: 4,
        pillPadding: 8,
        pillSpacing: 4,
        innerSpacing: 4,
        widgetFontSize: 11,
        iconSize: 14
    }
};

var DEFAULT_BAR_CONFIG = {
    position: "top",
    floating: true,
    density: "comfortable",
    opacity: 0.92,
    borderWidth: 1,
    pillRadius: 999,
    leftWidgets: ["workspaces", "focusedApp"],
    centerWidgets: ["clock"],
    rightWidgets: ["weather", "sysinfo", "media", "network", "battery", "controls", "systemTray", "notifications"]
};

var DEFAULT_WEATHER_CONFIG = {
    showCity: false,
    refreshMinutes: 20,
    unit: "C"
};

var DEFAULT_LOCK_CONFIG = {
    pamConfig: "vlock",
    backgroundMode: "screenshot", // "screenshot" | "image" | "solid"
    backgroundPath: "",
    blurStrength: 0.7,
    showSeconds: false,
    idleLockSeconds: 600,
    idleScreenOffSeconds: 900
};

var DEFAULT_SETTINGS = {
    configVersion: 1,
    bar: DEFAULT_BAR_CONFIG,
    weather: DEFAULT_WEATHER_CONFIG,
    lock: DEFAULT_LOCK_CONFIG,
    motionDuration: 2, // index into [0.5, 0.75, 1.0, 1.5, 2.0]; -1 disables motion
    animationEffect: "standard", // "standard" | "directional" | "depth"
    matugenEnabled: true,
    fallbackTheme: "void-material",
    fontSans: "Cantarell, Inter, Adwaita Sans, sans-serif",
    fontMono: "JetBrainsMono Nerd Font, monospace"
};

function densityValues(level) {
    return DENSITY_PRESETS[level] || DENSITY_PRESETS.comfortable;
}

function mergeBarConfig(raw) {
    var out = JSON.parse(JSON.stringify(DEFAULT_BAR_CONFIG));
    if (!raw || typeof raw !== "object")
        return out;
    for (var key in raw) {
        if (raw[key] !== undefined && raw[key] !== null)
            out[key] = raw[key];
    }
    return out;
}

function mergeWeatherConfig(raw) {
    var out = JSON.parse(JSON.stringify(DEFAULT_WEATHER_CONFIG));
    if (!raw || typeof raw !== "object")
        return out;
    for (var key in raw) {
        if (raw[key] !== undefined && raw[key] !== null)
            out[key] = raw[key];
    }
    return out;
}

function mergeLockConfig(raw) {
    var out = JSON.parse(JSON.stringify(DEFAULT_LOCK_CONFIG));
    if (!raw || typeof raw !== "object")
        return out;
    for (var key in raw) {
        if (raw[key] !== undefined && raw[key] !== null)
            out[key] = raw[key];
    }
    return out;
}
