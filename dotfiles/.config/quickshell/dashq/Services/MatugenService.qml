pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Common"

Singleton {
    id: root

    property bool available: false
    property bool running: false
    property var _pendingRequest: null
    property string lastError: ""

    signal completed(bool ok, string mode, string wallpaper)

    function requestGenerate(wallpaperPath, isLightMode) {
        if (!SettingsData.matugenEnabled || !available)
            return;
        const target = wallpaperPath ? Paths.expandTilde(String(wallpaperPath)) : SessionData.wallpaperPath;
        if (!target || target.length === 0)
            return;
        if (/\.(mp4|webm|mkv|mov)$/i.test(target))
            return;
        _pendingRequest = {
            wallpaper: target,
            mode: (isLightMode !== undefined ? isLightMode : SessionData.isLightMode) ? "light" : "dark"
        };
        debounceTimer.restart();
    }

    function regenerate() {
        requestGenerate(SessionData.wallpaperPath, SessionData.isLightMode);
    }

    function _runNext() {
        if (running || !_pendingRequest)
            return;
        const req = _pendingRequest;
        _pendingRequest = null;
        running = true;
        lastError = "";
        Paths.ensureDirs();
        // Ensure target parent directories exist before matugen writes templates
        Quickshell.execDetached([
            "mkdir", "-p",
            `${Paths.configDir}/mango`,
            `${Paths.configDir}/foot`,
            `${Paths.configDir}/fuzzel`,
            `${Paths.configDir}/fnott`,
            `${Paths.configDir}/gtk-3.0`,
            `${Paths.configDir}/gtk-4.0`,
            `${Paths.configDir}/qt6ct/colors`,
            `${Paths.configDir}/Kvantum/matugen`,
            `${Paths.configDir}/rovr/themes`,
            `${Paths.configDir}/fastfetch`,
            `${Paths.configDir}/qutebrowser`,
            `${Paths.home}/.local/share/qutebrowser/greasemonkey`,
            Paths.dashqCacheDir
        ]);
        matugenProc.activeMode = req.mode;
        matugenProc.activeWallpaper = req.wallpaper;
        matugenProc.command = [
            "matugen", "image", req.wallpaper,
            "-t", SettingsData.matugenScheme || "scheme-expressive",
            "-m", req.mode,
            "--source-color-index", "0",
            "-c", Paths.matugenConfigPath
        ];
        matugenProc.running = true;
    }

    Timer {
        id: debounceTimer
        interval: 150
        onTriggered: root._runNext()
    }

    Process {
        id: detectProc
        command: ["sh", "-c", "command -v matugen"]
        onExited: (exitCode) => {
            root.available = (exitCode === 0);
            if (root.available && SessionData.wallpaperPath.length > 0 && !Theme.usingMatugen)
                root.regenerate();
        }
    }

    Process {
        id: matugenProc
        property string activeMode: "dark"
        property string activeWallpaper: ""

        stderr: StdioCollector {
            onStreamFinished: {
                if (text && text.trim().length > 0)
                    root.lastError = text.trim();
            }
        }

        onExited: (exitCode) => {
            root.running = false;
            const ok = (exitCode === 0);
            if (!ok && root.lastError.length > 0)
                console.warn("dashq MatugenService:", root.lastError);
            root.completed(ok, activeMode, activeWallpaper);
            if (root._pendingRequest)
                root._runNext();
        }
    }

    Connections {
        target: SessionData
        function onWallpaperPathChanged() {
            if (SessionData._loading)
                return;
            root.regenerate();
        }
        function onIsLightModeChanged() {
            if (SessionData._loading)
                return;
            root.regenerate();
        }
    }

    Connections {
        target: SettingsData
        function onMatugenSchemeChanged() {
            root.regenerate();
        }
    }

    Component.onCompleted: detectProc.running = true
}
