pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

Singleton {
    id: root

    property string wallpaperPath: ""
    property bool isLightMode: false
    property bool barVisible: true
    property bool _loading: false

    function setWallpaper(path) {
        const clean = Paths.expandTilde(path ? String(path).trim() : "");
        if (clean === wallpaperPath)
            return;
        wallpaperPath = clean;
        save();
    }

    function setLightMode(light) {
        const next = !!light;
        if (next === isLightMode)
            return;
        isLightMode = next;
        save();
    }

    function toggleLightMode() {
        setLightMode(!isLightMode);
    }

    function toggleBarVisible() {
        barVisible = !barVisible;
        save();
    }

    function applyJson(rawText) {
        if (!rawText || rawText.trim().length === 0)
            return;
        _loading = true;
        try {
            const parsed = JSON.parse(rawText);
            if (typeof parsed.wallpaperPath === "string")
                wallpaperPath = parsed.wallpaperPath;
            if (typeof parsed.isLightMode === "boolean")
                isLightMode = parsed.isLightMode;
            if (typeof parsed.barVisible === "boolean")
                barVisible = parsed.barVisible;
        } catch (e) {
            console.warn("dashq SessionData: failed to parse session.json:", e);
        } finally {
            _loading = false;
        }
    }

    function save() {
        if (_loading)
            return;
        Paths.ensureDirs();
        sessionFile.setText(JSON.stringify({
            wallpaperPath: wallpaperPath,
            isLightMode: isLightMode,
            barVisible: barVisible
        }, null, 2) + "\n");
    }

    FileView {
        id: sessionFile
        path: Paths.sessionPath
        watchChanges: true
        printErrors: false
        onLoaded: root.applyJson(text())
        onFileChanged: reload()
    }
}
