pragma Singleton
import QtCore
import QtQuick
import Quickshell
import Quickshell.Io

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

    property string facePath: ""
    property string _faceMtime: ""
    property int faceVersion: 0
    readonly property string faceUrl: facePath !== "" ? `file://${facePath}?v=${faceVersion}` : ""

    function refreshFace() {
        if (!faceProc.running)
            faceProc.running = true;
    }

    Process {
        id: faceProc
        running: true
        command: [
            "sh", "-c",
            'for c in "$HOME/.face" "$HOME/.face.icon" "/var/lib/AccountsService/icons/${USER:-$(whoami)}"; do ' +
            '  if [ -n "$c" ] && [ -r "$c" ]; then ' +
            '    m=$(stat -L -c %Y "$c" 2>/dev/null || echo 0); ' +
            '    printf "%s\\n%s" "$c" "$m"; exit 0; ' +
            '  fi; ' +
            'done'
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const raw = text.trim();
                if (raw === "") {
                    if (root.facePath !== "") {
                        root.facePath = "";
                        root._faceMtime = "";
                        root.faceVersion += 1;
                    }
                    return;
                }
                const lines = raw.split("\n");
                const p = (lines[0] || "").trim();
                const m = (lines[1] || "0").trim();
                if (p !== root.facePath || m !== root._faceMtime) {
                    root.facePath = p;
                    root._faceMtime = m;
                    root.faceVersion += 1;
                }
            }
        }
    }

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
