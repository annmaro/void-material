import QtQuick
import Quickshell.Io
import "../../../Common"
import ".."

BarPill {
    id: root

    property bool hasBattery: false
    property int pct: 0
    property bool charging: false
    readonly property bool low: hasBattery && !charging && pct <= 20

    shown: hasBattery

    function parseBattery(rawText) {
        const line = (rawText || "").trim();
        if (!line) {
            hasBattery = false;
            return;
        }
        const parts = line.split("|");
        if (parts.length < 2) {
            hasBattery = false;
            return;
        }
        const cap = parseInt(parts[0], 10);
        const status = parts[1].trim();
        if (isNaN(cap)) {
            hasBattery = false;
            return;
        }
        hasBattery = true;
        pct = Math.max(0, Math.min(100, cap));
        charging = (status === "Charging" || status === "Full");
    }

    Process {
        id: batProc
        command: [
            "sh", "-c",
            "for b in /sys/class/power_supply/BAT*; do " +
            "  [ -r \"$b/capacity\" ] || continue; " +
            "  cap=$(cat \"$b/capacity\" 2>/dev/null); " +
            "  st=$(cat \"$b/status\" 2>/dev/null); " +
            "  echo \"${cap}|${st}\"; exit 0; " +
            "done"
        ]
        stdout: StdioCollector {
            onStreamFinished: root.parseBattery(text)
        }
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!batProc.running)
                batProc.running = true;
        }
    }

    Text {
        text: {
            if (root.charging) return "󰂄";
            if (root.pct >= 90) return "󰁹";
            if (root.pct >= 70) return "󰂀";
            if (root.pct >= 50) return "󰁾";
            if (root.pct >= 30) return "󰁼";
            if (root.pct >= 15) return "󰁺";
            return "󰂎";
        }
        color: {
            if (root.low) return Theme.error;
            if (root.charging) return Theme.tertiary;
            return Theme.primary;
        }
        font.family: Theme.fontMono
        font.pixelSize: BarMetrics.iconSize
    }

    Text {
        text: `${root.pct}%`
        color: root.low ? Theme.error : Theme.surfaceText
        font.family: Theme.fontSans
        font.pixelSize: BarMetrics.widgetFontSize
        font.weight: Font.Medium
    }
}
