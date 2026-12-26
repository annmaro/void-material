import QtQuick
import Quickshell
import Quickshell.Io
import "../../../Common"
import ".."

Column {
    id: page
    spacing: 14

    property var installedPlugins: []
    property bool busy: false
    property string statusText: ""
    property bool statusError: false
    property string pendingRemove: ""

    function _sanitizeName(raw) {
        return String(raw || "")
            .replace(/\/+$/, "")
            .replace(/\.git$/, "")
            .split("/")
            .pop()
            .replace(/[^a-zA-Z0-9._-]/g, "");
    }

    function _setStatus(msg, isErr) {
        statusText = msg || "";
        statusError = !!isErr;
    }

    function refreshList() {
        if (listProc.running)
            return;
        Paths.ensureDirs();
        listProc.running = true;
    }

    function installFromGit(urlRaw) {
        const url = String(urlRaw || "").trim();
        if (!url) {
            _setStatus("Enter a Git repository URL.", true);
            return;
        }
        if (!/^(https?:\/\/|ssh:\/\/|git@)/.test(url)) {
            _setStatus("URL must start with https://, http://, ssh://, or git@.", true);
            return;
        }
        const name = _sanitizeName(url);
        if (!name || name === "." || name === "..") {
            _setStatus("Could not derive a valid plugin folder name from URL.", true);
            return;
        }
        if (busy)
            return;
        busy = true;
        _setStatus(`Cloning ${name}...`, false);
        Paths.ensureDirs();
        installProc.mode = "git";
        installProc.targetName = name;
        installProc.command = ["git", "clone", "--depth", "1", url, `${Paths.pluginsDir}/${name}`];
        installProc.running = true;
    }

    function installFromLocal(pathRaw) {
        const expanded = Paths.expandTilde(String(pathRaw || "").trim()).replace(/\/+$/, "");
        if (!expanded) {
            _setStatus("Enter a local folder path.", true);
            return;
        }
        const name = _sanitizeName(expanded);
        if (!name || name === "." || name === "..") {
            _setStatus("Invalid local plugin directory name.", true);
            return;
        }
        if (busy)
            return;
        busy = true;
        _setStatus(`Installing ${name}...`, false);
        Paths.ensureDirs();
        installProc.mode = "local";
        installProc.targetName = name;
        installProc.command = ["cp", "-r", expanded, `${Paths.pluginsDir}/${name}`];
        installProc.running = true;
    }

    function removePlugin(name) {
        const clean = _sanitizeName(name);
        if (!clean || clean === "." || clean === ".." || busy)
            return;
        busy = true;
        pendingRemove = "";
        _setStatus(`Removing ${clean}...`, false);
        SettingsData.setPluginEnabled(clean, false);
        removeProc.targetName = clean;
        removeProc.command = ["rm", "-rf", `${Paths.pluginsDir}/${clean}`];
        removeProc.running = true;
    }

    function _parseList(rawText) {
        const lines = (rawText || "").split("\n").map(l => l.trim()).filter(Boolean);
        const out = [];
        for (let i = 0; i < lines.length; i++) {
            const parts = lines[i].split("\t");
            const id = parts[0] || "";
            if (!id)
                continue;
            out.push({
                id: id,
                title: parts[1] || id,
                version: parts[2] || "",
                description: parts[3] || ""
            });
        }
        installedPlugins = out;
    }

    Process {
        id: listProc
        command: [
            "sh", "-c",
            'dir="$1"; [ -d "$dir" ] || exit 0; '
            + 'for d in "$dir"/*/; do [ -d "$d" ] || continue; '
            + 'id=$(basename "$d"); title="$id"; ver=""; desc=""; '
            + 'if [ -f "$d/manifest.json" ] && command -v python3 >/dev/null 2>&1; then '
            + '  meta=$(python3 -c "import json,sys; m=json.load(open(sys.argv[1])); print(m.get(\'name\',\'\')+\'\\t\'+str(m.get(\'version\',\'\'))+\'\\t\'+m.get(\'description\',\'\').replace(\'\\n\',\' \'))" "$d/manifest.json" 2>/dev/null || true); '
            + '  if [ -n "$meta" ]; then printf "%s\\t%s\\n" "$id" "$meta"; continue; fi; '
            + 'fi; '
            + 'printf "%s\\t%s\\t%s\\t%s\\n" "$id" "$title" "$ver" "$desc"; '
            + 'done',
            "sh",
            Paths.pluginsDir
        ]
        stdout: StdioCollector {
            onStreamFinished: page._parseList(text)
        }
    }

    Process {
        id: installProc
        property string mode: ""
        property string targetName: ""

        stderr: StdioCollector {
            onStreamFinished: {
                if (text && text.trim().length > 0 && installProc._lastCode !== 0)
                    page._setStatus(text.trim().split("\n")[0], true);
            }
        }
        property int _lastCode: 0

        onExited: (exitCode) => {
            _lastCode = exitCode;
            page.busy = false;
            if (exitCode === 0) {
                page._setStatus(`Installed "${targetName}". Reload dashq after enabling.`, false);
                page.refreshList();
            } else if (!page.statusError) {
                page._setStatus(`Failed to install "${targetName}" (exit ${exitCode}).`, true);
            }
        }
    }

    Process {
        id: removeProc
        property string targetName: ""

        onExited: (exitCode) => {
            page.busy = false;
            if (exitCode === 0) {
                page._setStatus(`Removed "${targetName}". Reload dashq to apply.`, false);
                page.refreshList();
            } else {
                page._setStatus(`Failed to remove "${targetName}".`, true);
            }
        }
    }

    Component.onCompleted: refreshList()

    Column {
        width: parent.width
        spacing: 2

        Text {
            text: "Plugins"
            color: Theme.surfaceText
            font.family: Theme.fontSans
            font.pixelSize: 21
            font.weight: Font.Bold
        }

        Text {
            text: `Install and manage third-party Quickshell plugins in ${Paths.pluginsDir}`
            color: Theme.textMuted
            font.family: Theme.fontSans
            font.pixelSize: 13
            wrapMode: Text.WordWrap
            width: parent.width
        }
    }

    SettingSection {
        title: "Install Third-Party Plugin"
        description: "Install a plugin from a Git repository URL or copy one from a local directory."

        TextRow {
            showDivider: false
            label: "Install from Git URL"
            description: "Clones with `git clone --depth 1` into your dashq plugins directory."
            badgeText: "Restart"
            badgeTone: "warning"
            placeholderText: "https://github.com/user/dashq-plugin.git"
            mono: true
            onApplied: (val) => page.installFromGit(val)
        }

        TextRow {
            label: "Install from Local Folder"
            description: "Copies a local plugin directory into your dashq plugins directory."
            badgeText: "Restart"
            badgeTone: "warning"
            placeholderText: "~/Downloads/my-dashq-plugin"
            mono: true
            onApplied: (val) => page.installFromLocal(val)
        }

        Rectangle {
            visible: page.statusText.length > 0
            width: parent.width
            implicitHeight: statusLbl.implicitHeight + 16
            radius: Theme.radiusS
            color: page.statusError ? Theme.errorContainer : Theme.primaryContainer
            border.width: 1
            border.color: page.statusError ? Theme.error : Theme.withAlpha(Theme.primary, 0.35)

            Text {
                id: statusLbl
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: 10
                text: page.statusText
                color: page.statusError ? Theme.errorContainerText : Theme.primaryContainerText
                font.family: Theme.fontSans
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingSection {
        title: "Installed Plugins"
        description: "Enable or disable installed plugins. Changes take effect after reloading dashq."
        showReset: true
        resetLabel: "Refresh"
        onResetClicked: page.refreshList()

        Text {
            visible: page.installedPlugins.length === 0
            width: parent.width
            topPadding: 8
            bottomPadding: 4
            text: "No third-party plugins installed yet."
            color: Theme.textMuted
            font.family: Theme.fontSans
            font.pixelSize: 13
        }

        Repeater {
            model: page.installedPlugins

            delegate: Column {
                id: pluginEntry
                required property var modelData
                readonly property bool enabledState: SettingsData.isPluginEnabled(modelData.id)
                readonly property bool confirming: page.pendingRemove === modelData.id
                width: parent.width

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.borderSubtle
                }

                Item {
                    width: parent.width
                    implicitHeight: Math.max(infoCol.implicitHeight, actionRow.implicitHeight, 36) + 16

                    Column {
                        id: infoCol
                        anchors.left: parent.left
                        anchors.right: actionRow.left
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Row {
                            spacing: 6

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: pluginEntry.modelData.title
                                color: Theme.surfaceText
                                font.family: Theme.fontSans
                                font.pixelSize: 14
                                font.weight: Font.Medium
                            }

                            Badge {
                                visible: pluginEntry.modelData.version.length > 0
                                anchors.verticalCenter: parent.verticalCenter
                                text: `v${pluginEntry.modelData.version}`
                                tone: "neutral"
                            }
                        }

                        Text {
                            width: parent.width
                            text: pluginEntry.modelData.description.length > 0
                                ? pluginEntry.modelData.description
                                : `${Paths.pluginsDir}/${pluginEntry.modelData.id}`
                            color: Theme.textMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }

                    Row {
                        id: actionRow
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        // Remove / confirm button
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            implicitWidth: rmLbl.implicitWidth + 18
                            height: 28
                            radius: Theme.radiusS
                            color: pluginEntry.confirming
                                ? Theme.errorContainer
                                : (rmMouse.containsMouse ? Theme.surfaceContainerHigh : Theme.surfaceContainer)
                            border.width: 1
                            border.color: pluginEntry.confirming ? Theme.error : Theme.borderSubtle

                            Text {
                                id: rmLbl
                                anchors.centerIn: parent
                                text: pluginEntry.confirming ? "Confirm?" : "Remove"
                                color: pluginEntry.confirming ? Theme.error : Theme.surfaceVariantText
                                font.family: Theme.fontSans
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }

                            MouseArea {
                                id: rmMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: !page.busy
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (pluginEntry.confirming)
                                        page.removePlugin(pluginEntry.modelData.id);
                                    else
                                        page.pendingRemove = pluginEntry.modelData.id;
                                }
                            }
                        }

                        // Enable toggle
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 44
                            height: 24
                            radius: Theme.pillRadius
                            color: pluginEntry.enabledState ? Theme.primary : Theme.surfaceContainerHighest
                            border.width: 1
                            border.color: pluginEntry.enabledState ? Theme.primary : Theme.borderStrong

                            Behavior on color {
                                ColorAnimation { duration: Anims.fastEffectsMs }
                            }

                            Rectangle {
                                width: 18
                                height: 18
                                radius: Theme.pillRadius
                                anchors.verticalCenter: parent.verticalCenter
                                x: pluginEntry.enabledState ? parent.width - width - 3 : 3
                                color: pluginEntry.enabledState ? Theme.primaryText : Theme.surfaceVariantText

                                Behavior on x {
                                    NumberAnimation {
                                        duration: Anims.fastSpatialMs
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Anims.curves.fastSpatial
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: SettingsData.setPluginEnabled(pluginEntry.modelData.id, !pluginEntry.enabledState)
                            }
                        }
                    }
                }
            }
        }
    }
}
