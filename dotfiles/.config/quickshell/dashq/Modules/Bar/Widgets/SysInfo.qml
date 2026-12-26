import QtQuick
import Quickshell
import Quickshell.Io
import "../../../Common"
import ".."

BarPill {
    id: root

    property int cpuPct: 0
    property int ramPct: 0
    property int cpuTemp: -1

    property real _prevTotal: 0
    property real _prevIdle: 0

    function parseStats(rawText) {
        if (!rawText)
            return;
        const lines = rawText.split(/\r?\n/);
        for (let i = 0; i < lines.length; i++) {
            const line = lines[i].trim();
            if (line.startsWith("CPU|")) {
                const nums = line.slice(4).trim().split(/\s+/).map(n => parseFloat(n));
                if (nums.length >= 4 && !nums.slice(0, 4).some(isNaN)) {
                    const idle = nums[3] + (nums[4] || 0);
                    let total = 0;
                    for (let j = 0; j < nums.length; j++)
                        total += nums[j];
                    if (_prevTotal > 0 && total > _prevTotal) {
                        const dTotal = total - _prevTotal;
                        const dIdle = idle - _prevIdle;
                        cpuPct = Math.max(0, Math.min(100, Math.round(100 * (1 - dIdle / dTotal))));
                    }
                    _prevTotal = total;
                    _prevIdle = idle;
                }
            } else if (line.startsWith("RAM|")) {
                const p = parseInt(line.slice(4).trim(), 10);
                if (!isNaN(p))
                    ramPct = Math.max(0, Math.min(100, p));
            } else if (line.startsWith("TEMP|")) {
                const t = parseInt(line.slice(5).trim(), 10);
                if (!isNaN(t))
                    cpuTemp = Math.round(t / 1000);
            }
        }
    }

    Process {
        id: statsProc
        command: [
            "sh", "-c",
            "awk '/^cpu /{print \"CPU|\" $2,$3,$4,$5,$6,$7,$8,$9; exit}' /proc/stat; " +
            "awk '/MemTotal:/{t=$2} /MemAvailable:/{a=$2} END{if(t>0) printf \"RAM|%d\\n\", (t-a)*100/t}' /proc/meminfo; " +
            "temp=''; " +
            "for h in /sys/class/hwmon/hwmon*; do " +
            "  n=$(cat \"$h/name\" 2>/dev/null); " +
            "  if [ \"$n\" = \"coretemp\" ] || [ \"$n\" = \"k10temp\" ] || [ \"$n\" = \"zenpower\" ]; then " +
            "    [ -r \"$h/temp1_input\" ] && temp=$(cat \"$h/temp1_input\") && break; " +
            "  fi; " +
            "done; " +
            "if [ -z \"$temp\" ]; then " +
            "  for z in /sys/class/thermal/thermal_zone*; do " +
            "    if [ \"$(cat \"$z/type\" 2>/dev/null)\" = \"x86_pkg_temp\" ]; then " +
            "      [ -r \"$z/temp\" ] && temp=$(cat \"$z/temp\") && break; " +
            "    fi; " +
            "  done; " +
            "fi; " +
            "[ -n \"$temp\" ] && echo \"TEMP|$temp\" || true"
        ]
        stdout: StdioCollector {
            onStreamFinished: root.parseStats(text)
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!statsProc.running)
                statsProc.running = true;
        }
    }

    // CPU usage
    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Text {
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: "󰍛"
            color: root.cpuPct >= 85 ? Theme.error : Theme.primary
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.iconSize
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: `${root.cpuPct}%`
            color: root.cpuPct >= 85 ? Theme.error : Theme.surfaceText
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.widgetFontSize
            font.weight: Font.Medium
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: "/"
        color: BarMetrics.separatorColor
        font.family: Theme.fontMono
        font.pixelSize: BarMetrics.widgetFontSize
    }

    // RAM usage
    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Text {
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: "󰓅"
            color: root.ramPct >= 85 ? Theme.error : Theme.primary
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.iconSize
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: `${root.ramPct}%`
            color: root.ramPct >= 85 ? Theme.error : Theme.surfaceText
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.widgetFontSize
            font.weight: Font.Medium
        }
    }

    Text {
        visible: root.cpuTemp >= 0
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: "/"
        color: BarMetrics.separatorColor
        font.family: Theme.fontMono
        font.pixelSize: BarMetrics.widgetFontSize
    }

    // CPU temperature
    Row {
        visible: root.cpuTemp >= 0
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3

        Text {
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: "󰔏"
            color: root.cpuTemp >= 80 ? Theme.error : Theme.primary
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.iconSize
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: `${root.cpuTemp}°C`
            color: root.cpuTemp >= 80 ? Theme.error : Theme.surfaceText
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.widgetFontSize
            font.weight: Font.Medium
        }
    }
}
