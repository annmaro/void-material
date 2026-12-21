import QtQuick
import Quickshell
import Quickshell.Io
import "../../../Common"
import ".."

BarPill {
    id: root

    property bool available: false
    property int pct: 100

    shown: available
    interactive: true
    hovered: mouse.containsMouse

    function parseBrightness(rawText) {
        const line = (rawText || "").trim();
        if (!line) {
            available = false;
            return;
        }
        const parts = line.split(",");
        if (parts.length < 4) {
            available = false;
            return;
        }
        const pctStr = parts[3].replace("%", "");
        const val = parseInt(pctStr, 10);
        if (isNaN(val)) {
            available = false;
            return;
        }
        available = true;
        pct = Math.max(0, Math.min(100, val));
    }

    function adjust(delta) {
        const step = delta > 0 ? "5%+" : "5%-";
        Quickshell.execDetached(["brightnessctl", "set", step]);
        refreshDelay.restart();
    }

    Process {
        id: brightProc
        command: ["sh", "-c", "command -v brightnessctl >/dev/null 2>&1 && brightnessctl -c backlight -m 2>/dev/null | head -n1 || true"]
        stdout: StdioCollector {
            onStreamFinished: root.parseBrightness(text)
        }
    }

    Timer {
        id: refreshDelay
        interval: 80
        repeat: false
        onTriggered: {
            if (!brightProc.running)
                brightProc.running = true;
        }
    }

    Timer {
        interval: 2500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!brightProc.running)
                brightProc.running = true;
        }
    }

    Text {
        text: {
            if (root.pct >= 75) return "󰃠";
            if (root.pct >= 40) return "󰃟";
            return "󰃞";
        }
        color: Theme.primary
        font.family: Theme.fontMono
        font.pixelSize: BarMetrics.iconSize
    }

    Text {
        text: `${root.pct}%`
        color: Theme.surfaceText
        font.family: Theme.fontSans
        font.pixelSize: BarMetrics.widgetFontSize
        font.weight: Font.Medium
    }

    overlay: MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onWheel: (wheel) => {
            root.adjust(wheel.angleDelta.y);
        }
    }
}
