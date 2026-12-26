pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property string activePopup: ""
    property bool pinned: false
    property var _anchors: ({})
    property string _pendingPopup: ""
    property int openDelayMs: 120
    property int closeDelayMs: 240

    signal settingsOpenRequested(string page)

    function requestSettings(page) {
        close();
        settingsOpenRequested(page || "");
    }

    function setAnchorX(name, centerX) {
        const key = String(name || "").trim();
        if (!key)
            return;
        const next = Object.assign({}, _anchors);
        next[key] = centerX;
        _anchors = next;
    }

    function anchorX(name) {
        const key = String(name || "").trim();
        const val = _anchors[key];
        return (typeof val === "number" && isFinite(val)) ? val : -1;
    }

    Timer {
        id: openTimer
        interval: root.openDelayMs
        repeat: false
        onTriggered: {
            if (root._pendingPopup) {
                root.activePopup = root._pendingPopup;
                root.pinned = false;
                root._pendingPopup = "";
            }
        }
    }

    Timer {
        id: closeTimer
        interval: root.closeDelayMs
        repeat: false
        onTriggered: {
            if (!root.pinned)
                root.activePopup = "";
        }
    }

    function hoverEnterPill(name) {
        const key = String(name || "").trim();
        if (!key)
            return;
        closeTimer.stop();
        if (activePopup === key) {
            openTimer.stop();
            _pendingPopup = "";
            return;
        }
        // Switch immediately if another hover popup is already open
        if (activePopup.length > 0 && !pinned) {
            openTimer.stop();
            _pendingPopup = "";
            activePopup = key;
            return;
        }
        _pendingPopup = key;
        openTimer.restart();
    }

    function hoverLeavePill(name) {
        const key = String(name || "").trim();
        if (_pendingPopup === key) {
            openTimer.stop();
            _pendingPopup = "";
        }
        if (activePopup === key && !pinned)
            closeTimer.restart();
    }

    function hoverEnterPopup(name) {
        const key = String(name || "").trim();
        if (activePopup === key)
            closeTimer.stop();
    }

    function hoverLeavePopup(name) {
        const key = String(name || "").trim();
        if (activePopup === key && !pinned)
            closeTimer.restart();
    }

    function togglePin(name) {
        const key = String(name || "").trim();
        openTimer.stop();
        closeTimer.stop();
        _pendingPopup = "";
        if (!key) {
            activePopup = "";
            pinned = false;
            return "";
        }
        if (activePopup === key && pinned) {
            activePopup = "";
            pinned = false;
            return "";
        }
        activePopup = key;
        pinned = true;
        return activePopup;
    }

    function toggle(name) {
        return togglePin(name);
    }

    function open(name) {
        openTimer.stop();
        closeTimer.stop();
        _pendingPopup = "";
        activePopup = String(name || "").trim();
        pinned = true;
        return activePopup;
    }

    function close() {
        openTimer.stop();
        closeTimer.stop();
        _pendingPopup = "";
        activePopup = "";
        pinned = false;
    }

    function isOpen(name) {
        return activePopup === String(name || "");
    }
}
