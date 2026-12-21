import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "../../../Common"
import ".."

BarPill {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property int volumePct: sink && sink.audio ? Math.round(sink.audio.volume * 100) : 0

    property bool hasBacklight: false
    property int brightnessPct: 100

    interactive: true
    active: PopupState.activePopup === "controls"
    hovered: mouse.containsMouse

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    function parseBrightness(rawText) {
        const line = (rawText || "").trim();
        if (!line) {
            hasBacklight = false;
            return;
        }
        const parts = line.split(",");
        if (parts.length < 4) {
            hasBacklight = false;
            return;
        }
        const val = parseInt(parts[3].replace("%", ""), 10);
        if (isNaN(val)) {
            hasBacklight = false;
            return;
        }
        hasBacklight = true;
        brightnessPct = Math.max(0, Math.min(100, val));
    }

    function adjustBrightness(delta) {
        const step = delta > 0 ? "5%+" : "5%-";
        Quickshell.execDetached(["brightnessctl", "set", step]);
        refreshDelay.restart();
    }

    function adjustVolume(delta) {
        if (!root.sink || !root.sink.audio)
            return;
        const step = delta > 0 ? 0.05 : -0.05;
        root.sink.audio.volume = Math.max(0.0, Math.min(1.5, root.sink.audio.volume + step));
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

    // Brightness section
    Row {
        id: brightPart
        visible: root.hasBacklight
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Text {
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: root.brightnessPct >= 75 ? "󰃠" : (root.brightnessPct >= 40 ? "󰃟" : "󰃞")
            color: Theme.primary
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.iconSize
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: `${root.brightnessPct}%`
            color: Theme.surfaceText
            font.family: Theme.fontSans
            font.pixelSize: BarMetrics.widgetFontSize
            font.weight: Font.Medium
        }
    }

    // Subtle divider when both are visible
    Rectangle {
        visible: root.hasBacklight
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: Math.round(BarMetrics.barHeight * 0.42)
        color: Theme.borderSubtle
    }

    // Volume section
    Row {
        id: volPart
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Text {
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: {
                if (root.muted || root.volumePct === 0) return "󰝟";
                if (root.volumePct < 35) return "󰕿";
                if (root.volumePct < 70) return "󰖀";
                return "󰕾";
            }
            color: root.muted ? Theme.textMuted : Theme.primary
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.iconSize
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: root.muted ? "Muted" : `${root.volumePct}%`
            color: root.muted ? Theme.textMuted : Theme.surfaceText
            font.family: Theme.fontSans
            font.pixelSize: BarMetrics.widgetFontSize
            font.weight: Font.Medium
        }
    }

    overlay: MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onEntered: PopupState.hoverEnterPill("controls")
        onExited: PopupState.hoverLeavePill("controls")
        onClicked: (event) => {
            if (event.button === Qt.RightButton) {
                Quickshell.execDetached(["pavucontrol"]);
                return;
            }
            PopupState.togglePin("controls");
        }
        onWheel: (wheel) => {
            if (root.hasBacklight && wheel.x < width * 0.5)
                root.adjustBrightness(wheel.angleDelta.y);
            else
                root.adjustVolume(wheel.angleDelta.y);
        }
    }
}
