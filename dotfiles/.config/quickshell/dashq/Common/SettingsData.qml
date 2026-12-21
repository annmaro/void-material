pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."
import "SettingsDefaults.js" as Defaults

Singleton {
    id: root

    property int configVersion: Defaults.DEFAULT_SETTINGS.configVersion
    property var bar: JSON.parse(JSON.stringify(Defaults.DEFAULT_BAR_CONFIG))
    property var weather: JSON.parse(JSON.stringify(Defaults.DEFAULT_WEATHER_CONFIG))
    property var lock: JSON.parse(JSON.stringify(Defaults.DEFAULT_LOCK_CONFIG))
    property int motionDuration: Defaults.DEFAULT_SETTINGS.motionDuration
    property string animationEffect: Defaults.DEFAULT_SETTINGS.animationEffect
    property bool matugenEnabled: Defaults.DEFAULT_SETTINGS.matugenEnabled
    property string fallbackTheme: Defaults.DEFAULT_SETTINGS.fallbackTheme
    property string fontSans: Defaults.DEFAULT_SETTINGS.fontSans
    property string fontMono: Defaults.DEFAULT_SETTINGS.fontMono

    property bool _loading: false
    readonly property var density: Defaults.densityValues(bar?.density ?? "comfortable")

    function setDensity(level) {
        if (Defaults.DENSITY_LEVELS.indexOf(level) < 0)
            return false;
        const next = JSON.parse(JSON.stringify(bar));
        next.density = level;
        bar = next;
        save();
        return true;
    }

    function setFloating(enabled) {
        const next = JSON.parse(JSON.stringify(bar));
        next.floating = !!enabled;
        bar = next;
        save();
    }

    function applyJson(rawText) {
        if (!rawText || rawText.trim().length === 0)
            return;
        _loading = true;
        try {
            const parsed = JSON.parse(rawText);
            if (parsed.configVersion !== undefined)
                configVersion = parsed.configVersion;
            if (parsed.bar !== undefined)
                bar = Defaults.mergeBarConfig(parsed.bar);
            if (parsed.weather !== undefined)
                weather = Defaults.mergeWeatherConfig(parsed.weather);
            if (parsed.lock !== undefined)
                lock = Defaults.mergeLockConfig(parsed.lock);
            if (parsed.motionDuration !== undefined)
                motionDuration = parsed.motionDuration;
            if (parsed.animationEffect !== undefined)
                animationEffect = String(parsed.animationEffect);
            if (parsed.matugenEnabled !== undefined)
                matugenEnabled = !!parsed.matugenEnabled;
            if (parsed.fallbackTheme !== undefined)
                fallbackTheme = String(parsed.fallbackTheme);
            if (parsed.fontSans !== undefined)
                fontSans = String(parsed.fontSans);
            if (parsed.fontMono !== undefined)
                fontMono = String(parsed.fontMono);
        } catch (e) {
            console.warn("dashq SettingsData: failed to parse settings.json:", e);
        } finally {
            _loading = false;
        }
    }

    function serialize() {
        return JSON.stringify({
            configVersion: configVersion,
            bar: bar,
            weather: weather,
            lock: lock,
            motionDuration: motionDuration,
            animationEffect: animationEffect,
            matugenEnabled: matugenEnabled,
            fallbackTheme: fallbackTheme,
            fontSans: fontSans,
            fontMono: fontMono
        }, null, 2) + "\n";
    }

    function save() {
        if (_loading)
            return;
        Paths.ensureDirs();
        settingsFile.setText(serialize());
    }

    FileView {
        id: settingsFile
        path: Paths.settingsPath
        watchChanges: true
        printErrors: false
        onLoaded: root.applyJson(text())
        onFileChanged: reload()
    }
}
