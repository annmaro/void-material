import QtQuick
import Quickshell
import Quickshell.Io
import "../../../Common"
import ".."

BarPill {
    id: root

    property string state: "offline" // "wifi" | "eth" | "offline"
    property string label: "Offline"
    interactive: true
    hovered: mouse.containsMouse

    function parseStatus(rawText) {
        const line = (rawText || "").trim();
        if (!line) {
            state = "offline";
            label = "Offline";
            return;
        }
        const sep = line.indexOf("|");
        const kind = sep >= 0 ? line.slice(0, sep) : line;
        const name = sep >= 0 ? line.slice(sep + 1).trim() : "";
        state = kind;
        if (kind === "wifi")
            label = name || "Wi-Fi";
        else if (kind === "eth")
            label = name || "Ethernet";
        else
            label = "Offline";
    }

    Process {
        id: netProc
        command: [
            "sh", "-c",
            "for f in /sys/class/net/*; do " +
            "  [ -e \"$f/device\" ] || continue; " +
            "  n=$(basename \"$f\"); " +
            "  [ -r \"$f/operstate\" ] && [ \"$(cat \"$f/operstate\")\" = \"up\" ] || continue; " +
            "  if [ -d \"$f/wireless\" ]; then " +
            "    ssid=$(iwctl station \"$n\" show 2>/dev/null | awk -F'Connected network' '/Connected network/{print $2}' | xargs); " +
            "    [ -z \"$ssid\" ] && ssid=$(iw dev \"$n\" link 2>/dev/null | awk '/SSID:/{sub(/.*SSID: /, \"\"); print}'); " +
            "    echo \"wifi|$ssid\"; exit 0; " +
            "  else " +
            "    echo \"eth|$n\"; exit 0; " +
            "  fi; " +
            "done; echo \"offline|\""
        ]
        stdout: StdioCollector {
            onStreamFinished: root.parseStatus(text)
        }
    }

    Timer {
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!netProc.running)
                netProc.running = true;
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: {
            if (root.state === "wifi") return "󰤨";
            if (root.state === "eth") return "󰈀";
            return "󰤮";
        }
        color: root.state === "offline" ? Theme.error : Theme.primary
        font.family: Theme.fontMono
        font.pixelSize: BarMetrics.iconSize
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: root.label
        color: Theme.surfaceText
        font.family: Theme.fontSans
        font.pixelSize: BarMetrics.widgetFontSize
        font.weight: Font.Medium
        elide: Text.ElideRight
        width: Math.min(implicitWidth, 120)
    }

    overlay: MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Quickshell.execDetached(["footclient", "-e", "impala"])
    }
}
