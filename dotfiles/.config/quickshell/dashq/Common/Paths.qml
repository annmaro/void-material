pragma Singleton
import QtCore
import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property string homeDir: strip(StandardPaths.writableLocation(StandardPaths.HomeLocation))
    readonly property string configDir: strip(StandardPaths.writableLocation(StandardPaths.ConfigLocation))
    readonly property string stateDir: strip(StandardPaths.writableLocation(StandardPaths.GenericStateLocation))
    readonly property string cacheDir: strip(StandardPaths.writableLocation(StandardPaths.GenericCacheLocation))

    readonly property string dashqConfigDir: `${configDir}/dashq`
    readonly property string dashqStateDir: `${stateDir}/dashq`
    readonly property string dashqCacheDir: `${cacheDir}/dashq`

    readonly property string settingsPath: `${dashqConfigDir}/settings.json`
    readonly property string sessionPath: `${dashqStateDir}/session.json`
    readonly property string colorsPath: `${dashqCacheDir}/colors.json`
    readonly property string pluginsDir: `${dashqConfigDir}/plugins`

    readonly property string shellDir: strip(Qt.resolvedUrl(".."))
    readonly property string matugenConfigPath: `${shellDir}/matugen/config.toml`

    function strip(path) {
        if (!path)
            return "";
        const raw = path.toString();
        try {
            return decodeURIComponent(raw).replace(/^file:\/\//, "").replace(/\/$/, "");
        } catch (e) {
            return raw.replace(/^file:\/\//, "").replace(/\/$/, "");
        }
    }

    function expandTilde(path) {
        if (!path || !path.startsWith("~"))
            return path || "";
        return `${homeDir}${path.substring(1)}`;
    }

    function ensureDirs() {
        Quickshell.execDetached(["mkdir", "-p", dashqConfigDir, dashqStateDir, dashqCacheDir, pluginsDir]);
    }

    Component.onCompleted: ensureDirs()
}
