pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../Common"

Singleton {
    id: root

    property var notifications: []
    readonly property int count: notifications.length
    property var _removeQueue: []
    property string _activeRemoveId: ""
    readonly property string helperPath: `${Paths.homeDir}/.local/bin/dashq-notifications`

    signal clearRequested()

    function _parseList(rawText) {
        const text = (rawText || "").trim();
        if (!text)
            return;
        try {
            const parsed = JSON.parse(text);
            if (Array.isArray(parsed))
                notifications = parsed;
        } catch (e) {
            console.warn("dashq NotificationService: failed to parse JSON:", e);
        }
    }

    function refresh() {
        if (!listProc.running && !clearProc.running && !removeProc.running)
            listProc.running = true;
    }

    function remove(id) {
        const targetId = String(id || "");
        if (!targetId)
            return;
        notifications = notifications.filter(item => String(item.id || "") !== targetId);
        _removeQueue.push(targetId);
        _drainRemoveQueue();
    }

    function _drainRemoveQueue() {
        if (removeProc.running || _removeQueue.length === 0)
            return;
        _activeRemoveId = _removeQueue.shift();
        removeProc.command = [helperPath, "remove", _activeRemoveId];
        removeProc.running = true;
    }

    function clearAll() {
        _removeQueue = [];
        notifications = [];
        if (!clearProc.running)
            clearProc.running = true;
    }

    Process {
        id: listProc
        command: [root.helperPath, "list"]
        stdout: StdioCollector {
            onStreamFinished: root._parseList(text)
        }
    }

    Process {
        id: removeProc
        stdout: StdioCollector {
            onStreamFinished: {
                if (root._removeQueue.length === 0)
                    root._parseList(text);
            }
        }
        onExited: {
            root._activeRemoveId = "";
            if (root._removeQueue.length > 0)
                root._drainRemoveQueue();
        }
    }

    Process {
        id: clearProc
        command: [root.helperPath, "clear"]
        stdout: StdioCollector {
            onStreamFinished: root.notifications = []
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
