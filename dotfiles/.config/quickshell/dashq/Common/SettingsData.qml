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
    property string matugenScheme: Defaults.DEFAULT_SETTINGS.matugenScheme
    property string fallbackTheme: Defaults.DEFAULT_SETTINGS.fallbackTheme
    property string fontSans: Defaults.DEFAULT_SETTINGS.fontSans
    property string fontMono: Defaults.DEFAULT_SETTINGS.fontMono
    property var enabledPlugins: []

    property bool _loading: false
    property string _lastSavedText: ""
    readonly property var density: Defaults.densityValues(bar?.density ?? "comfortable")

    function _clone(obj) {
        return JSON.parse(JSON.stringify(obj));
    }

    function setDensity(level) {
        if (Defaults.DENSITY_LEVELS.indexOf(level) < 0)
            return false;
        setBar("density", level);
        return true;
    }

    function setFloating(enabled) {
        setBar("floating", !!enabled);
    }

    function setPluginEnabled(name, enabled) {
        const key = String(name || "").trim();
        if (!key)
            return;
        const next = (Array.isArray(enabledPlugins) ? enabledPlugins : []).filter(item => item !== key);
        if (enabled)
            next.push(key);
        enabledPlugins = next;
        save();
    }

    function isPluginEnabled(name) {
        const key = String(name || "").trim();
        return Array.isArray(enabledPlugins) && enabledPlugins.indexOf(key) >= 0;
    }

    function setBar(key, value) {
        const next = _clone(bar);
        next[key] = value;
        bar = next;
        scheduleSave();
    }

    function resetBar(key) {
        setBar(key, _clone(Defaults.defaultValueFor("bar", key)));
    }

    function setWeather(key, value) {
        const next = _clone(weather);
        next[key] = value;
        weather = next;
        scheduleSave();
    }

    function resetWeather(key) {
        setWeather(key, _clone(Defaults.defaultValueFor("weather", key)));
    }

    function setLock(key, value) {
        const next = _clone(lock);
        next[key] = value;
        lock = next;
        scheduleSave();
    }

    function resetLock(key) {
        setLock(key, _clone(Defaults.defaultValueFor("lock", key)));
    }

    function setRoot(key, value) {
        if (key === "motionDuration")
            motionDuration = value;
        else if (key === "animationEffect")
            animationEffect = String(value);
        else if (key === "matugenEnabled")
            matugenEnabled = !!value;
        else if (key === "matugenScheme")
            matugenScheme = String(value);
        else if (key === "fallbackTheme")
            fallbackTheme = String(value);
        else if (key === "fontSans")
            fontSans = String(value);
        else if (key === "fontMono")
            fontMono = String(value);
        else
            return;
        scheduleSave();
    }

    function resetRoot(key) {
        setRoot(key, Defaults.defaultValueFor("root", key));
    }

    function resetSection(section) {
        if (section === "bar") {
            bar = _clone(Defaults.DEFAULT_BAR_CONFIG);
        } else if (section === "weather") {
            weather = _clone(Defaults.DEFAULT_WEATHER_CONFIG);
        } else if (section === "lock") {
            lock = _clone(Defaults.DEFAULT_LOCK_CONFIG);
        } else if (section === "appearance") {
            motionDuration = Defaults.DEFAULT_SETTINGS.motionDuration;
            animationEffect = Defaults.DEFAULT_SETTINGS.animationEffect;
            matugenEnabled = Defaults.DEFAULT_SETTINGS.matugenEnabled;
            matugenScheme = Defaults.DEFAULT_SETTINGS.matugenScheme;
            fallbackTheme = Defaults.DEFAULT_SETTINGS.fallbackTheme;
            fontSans = Defaults.DEFAULT_SETTINGS.fontSans;
            fontMono = Defaults.DEFAULT_SETTINGS.fontMono;
        } else {
            return;
        }
        save();
    }

    function isDefault(section, key, currentValue) {
        return Defaults.valuesEqual(currentValue, Defaults.defaultValueFor(section, key));
    }

    function applyJson(rawText) {
        if (!rawText || rawText.trim().length === 0)
            return;
        if (rawText === _lastSavedText)
            return;
        _loading = true;
        let needsMigrationSave = false;
        try {
            const parsed = JSON.parse(rawText);
            const loadedVersion = parsed.configVersion ?? 1;
            if (parsed.configVersion !== undefined)
                configVersion = parsed.configVersion;
            if (parsed.bar !== undefined) {
                const mergedBar = Defaults.mergeBarConfig(parsed.bar);
                if (loadedVersion < 2) {
                    mergedBar.floating = false;
                    mergedBar.opacity = 0.75;
                    mergedBar.widgetOpacity = 0.75;
                    mergedBar.popupOpacity = 0.75;
                    mergedBar.borderWidth = 0;
                    mergedBar.pillRadius = 0;
                    mergedBar.clockFormat = "HH:mm ddd d MMM";
                    configVersion = 2;
                    needsMigrationSave = true;
                }
                bar = mergedBar;
            }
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
            if (parsed.matugenScheme !== undefined)
                matugenScheme = String(parsed.matugenScheme);
            if (parsed.fallbackTheme !== undefined)
                fallbackTheme = String(parsed.fallbackTheme);
            if (parsed.fontSans !== undefined)
                fontSans = String(parsed.fontSans);
            if (parsed.fontMono !== undefined)
                fontMono = String(parsed.fontMono);
            if (Array.isArray(parsed.enabledPlugins))
                enabledPlugins = parsed.enabledPlugins.map(item => String(item));
        } catch (e) {
            console.warn("dashq SettingsData: failed to parse settings.json:", e);
        } finally {
            _loading = false;
            if (needsMigrationSave)
                scheduleSave();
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
            matugenScheme: matugenScheme,
            fallbackTheme: fallbackTheme,
            fontSans: fontSans,
            fontMono: fontMono,
            enabledPlugins: enabledPlugins
        }, null, 2) + "\n";
    }

    function scheduleSave() {
        if (_loading)
            return;
        saveTimer.restart();
    }

    function flushSave() {
        if (_loading)
            return;
        const text = serialize();
        if (text === _lastSavedText)
            return;
        _lastSavedText = text;
        Paths.ensureDirs();
        settingsFile.setText(text);
    }

    function save() {
        saveTimer.stop();
        flushSave();
    }

    Timer {
        id: saveTimer
        interval: 250
        repeat: false
        onTriggered: root.flushSave()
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
