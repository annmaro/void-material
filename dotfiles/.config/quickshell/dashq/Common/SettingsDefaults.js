.pragma library

var DENSITY_LEVELS = ["spacious", "comfortable", "compact", "dense"];

var DENSITY_PRESETS = {
    spacious: {
        barHeight: 42,
        outerMargin: 8,
        pillPadding: 14,
        pillSpacing: 8,
        innerSpacing: 8,
        widgetFontSize: 15,
        iconSize: 19
    },
    comfortable: {
        barHeight: 34,
        outerMargin: 6,
        pillPadding: 12,
        pillSpacing: 6,
        innerSpacing: 6,
        widgetFontSize: 14,
        iconSize: 16
    },
    compact: {
        barHeight: 32,
        outerMargin: 4,
        pillPadding: 10,
        pillSpacing: 5,
        innerSpacing: 5,
        widgetFontSize: 13,
        iconSize: 16
    },
    dense: {
        barHeight: 28,
        outerMargin: 4,
        pillPadding: 8,
        pillSpacing: 4,
        innerSpacing: 4,
        widgetFontSize: 12,
        iconSize: 15
    }
};

var MATUGEN_SCHEMES = [
    { value: "scheme-expressive", label: "Expressive" },
    { value: "scheme-tonal-spot", label: "Tonal Spot" },
    { value: "scheme-vibrant", label: "Vibrant" },
    { value: "scheme-fidelity", label: "Fidelity" },
    { value: "scheme-content", label: "Content" },
    { value: "scheme-fruit-salad", label: "Fruit Salad" },
    { value: "scheme-rainbow", label: "Rainbow" },
    { value: "scheme-neutral", label: "Neutral" },
    { value: "scheme-monochrome", label: "Monochrome" },
    { value: "scheme-smart", label: "Smart" }
];

var MOTION_PRESETS = [
    { value: -1, label: "Off" },
    { value: 0, label: "0.5×" },
    { value: 1, label: "0.75×" },
    { value: 2, label: "1.0×" },
    { value: 3, label: "1.5×" },
    { value: 4, label: "2.0×" }
];

var ALL_BAR_WIDGETS = [
    { id: "workspaces", label: "Workspaces", description: "Tag indicators and switcher" },
    { id: "focusedApp", label: "Focused App", description: "Active window title" },
    { id: "clock", label: "Clock", description: "Date and time pill" },
    { id: "media", label: "Media", description: "MPRIS now-playing controls" },
    { id: "weather", label: "Weather", description: "Current conditions and temperature" },
    { id: "sysinfo", label: "System Info", description: "CPU and memory usage" },
    { id: "network", label: "Network", description: "Connectivity status" },
    { id: "audio", label: "Audio", description: "Standalone volume pill" },
    { id: "brightness", label: "Brightness", description: "Standalone backlight pill" },
    { id: "battery", label: "Battery", description: "Battery charge level" },
    { id: "controls", label: "Controls", description: "Combined brightness & volume pill" },
    { id: "systemTray", label: "System Tray", description: "StatusNotifier tray icons" },
    { id: "notifications", label: "Notifications", description: "Notification bell and counter" }
];

var DEFAULT_BAR_CONFIG = {
    position: "top",
    floating: false,
    density: "comfortable",
    opacity: 0.75,
    widgetOpacity: 0.75,
    popupOpacity: 0.75,
    borderWidth: 0,
    pillRadius: 0,
    clockFormat: "HH:mm ddd d MMM",
    leftWidgets: ["workspaces", "focusedApp"],
    centerWidgets: ["clock", "media"],
    rightWidgets: ["weather", "sysinfo", "network", "battery", "controls", "systemTray", "notifications"]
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
    configVersion: 2,
    bar: DEFAULT_BAR_CONFIG,
    weather: DEFAULT_WEATHER_CONFIG,
    lock: DEFAULT_LOCK_CONFIG,
    motionDuration: 2, // index into [0.5, 0.75, 1.0, 1.5, 2.0]; -1 disables motion
    animationEffect: "standard", // "standard" | "directional" | "depth"
    matugenEnabled: true,
    matugenScheme: "scheme-expressive",
    fallbackTheme: "void-material",
    fontSans: "JetBrainsMono Nerd Font, monospace",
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

function defaultValueFor(section, key) {
    if (section === "bar")
        return DEFAULT_BAR_CONFIG[key];
    if (section === "weather")
        return DEFAULT_WEATHER_CONFIG[key];
    if (section === "lock")
        return DEFAULT_LOCK_CONFIG[key];
    return DEFAULT_SETTINGS[key];
}

function valuesEqual(a, b) {
    if (a === b)
        return true;
    if (typeof a === "object" || typeof b === "object")
        return JSON.stringify(a) === JSON.stringify(b);
    return false;
}
