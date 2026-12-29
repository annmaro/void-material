import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import "../../Common"
import "../Bar"

PanelWindow {
    id: win

    readonly property bool isOpen: PopupState.activePopup === "controls"
    readonly property bool isBottom: BarMetrics.position === "bottom"

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property int volumePct: sink && sink.audio ? Math.round(sink.audio.volume * 100) : 0

    property bool hasBacklight: false
    property int brightnessPct: 100

    readonly property int padLeft: 18
    readonly property int padRight: 4
    readonly property int padTop: 18
    readonly property int padBottom: 24

    PopupMotion {
        id: motion
        open: win.isOpen
        isBottom: win.isBottom
    }

    visible: motion.windowVisible
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.namespace: "dashq-popup"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: !isBottom
        bottom: isBottom
        right: true
    }

    margins {
        top: !isBottom ? Math.max(0, BarMetrics.barHeight + BarMetrics.outerMargin + 6 - padTop) : 0
        bottom: isBottom ? Math.max(0, BarMetrics.barHeight + BarMetrics.outerMargin + 6 - padBottom) : 0
        right: Math.max(0, (BarMetrics.floating ? BarMetrics.outerMargin : 8) - padRight)
    }

    implicitWidth: 280 + padLeft + padRight
    implicitHeight: card.implicitHeight + padTop + padBottom

    PwObjectTracker {
        objects: win.sink ? [win.sink] : []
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

    function setBrightness(pct) {
        const clamped = Math.max(1, Math.min(100, Math.round(pct)));
        brightnessPct = clamped;
        Quickshell.execDetached(["brightnessctl", "set", `${clamped}%`]);
    }

    function setVolume(pct) {
        if (!sink || !sink.audio)
            return;
        const clamped = Math.max(0, Math.min(100, Math.round(pct)));
        sink.audio.volume = clamped / 100.0;
        if (clamped > 0 && sink.audio.muted)
            sink.audio.muted = false;
    }

    Process {
        id: brightPoll
        command: ["sh", "-c", "command -v brightnessctl >/dev/null 2>&1 && brightnessctl -c backlight -m 2>/dev/null | head -n1 || true"]
        stdout: StdioCollector {
            onStreamFinished: win.parseBrightness(text)
        }
    }

    onIsOpenChanged: {
        if (isOpen && !brightPoll.running)
            brightPoll.running = true;
    }

    Timer {
        interval: 2500
        running: win.isOpen
        repeat: true
        onTriggered: {
            if (!brightPoll.running)
                brightPoll.running = true;
        }
    }

    Rectangle {
        id: card
        x: win.padLeft
        y: win.padTop
        width: parent.width - win.padLeft - win.padRight
        implicitHeight: body.implicitHeight + 32
        radius: Theme.radiusXL
        color: BarMetrics.popupFill
        border.width: 1
        border.color: Theme.borderSubtle
        opacity: motion.opacityValue
        transform: [
            Scale {
                origin.x: card.width
                origin.y: win.isBottom ? card.height : 0
                xScale: Math.max(0.0, motion.scaleValue)
                yScale: Math.max(0.0, motion.scaleValue)
            },
            Translate {
                y: motion.translateY
            }
        ]

        HoverHandler {
            enabled: win.isOpen
            onHoveredChanged: {
                if (hovered) PopupState.hoverEnterPopup("controls");
                else PopupState.hoverLeavePopup("controls");
            }
        }

        Column {
            id: body
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 16
            spacing: 14

            // Brightness slider
            Column {
                width: parent.width
                visible: win.hasBacklight
                spacing: 8

                Item {
                    width: parent.width
                    height: 20

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: win.brightnessPct >= 75 ? "󰃠" : (win.brightnessPct >= 40 ? "󰃟" : "󰃞")
                            color: Theme.primary
                            font.family: Theme.fontMono
                            font.pixelSize: 16
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Brightness"
                            color: Theme.surfaceText
                            font.family: Theme.fontSans
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: `${win.brightnessPct}%`
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }

                Item {
                    id: brightTrack
                    width: parent.width
                    height: 22

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 8
                        radius: Theme.pillRadius
                        color: Theme.surfaceContainerHighest

                        Rectangle {
                            height: parent.height
                            width: Math.max(8, parent.width * (win.brightnessPct / 100.0))
                            radius: Theme.pillRadius
                            color: Theme.primary
                        }
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        x: Math.max(0, Math.min(parent.width - width, parent.width * (win.brightnessPct / 100.0) - width / 2))
                        width: 16
                        height: 16
                        radius: Theme.pillRadius
                        color: Theme.primary
                        border.width: 2
                        border.color: Theme.surfaceContainer
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onPressed: (e) => win.setBrightness((e.x / width) * 100)
                        onPositionChanged: (e) => {
                            if (pressed) win.setBrightness((e.x / width) * 100);
                        }
                        onWheel: (w) => win.setBrightness(win.brightnessPct + (w.angleDelta.y > 0 ? 5 : -5))
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
                visible: win.hasBacklight
            }

            // Volume slider
            Column {
                width: parent.width
                spacing: 8

                Item {
                    width: parent.width
                    height: 22

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: {
                                if (win.muted || win.volumePct === 0) return "󰝟";
                                if (win.volumePct < 35) return "󰕿";
                                if (win.volumePct < 70) return "󰖀";
                                return "󰕾";
                            }
                            color: win.muted ? Theme.textMuted : Theme.primary
                            font.family: Theme.fontMono
                            font.pixelSize: 16
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Volume"
                            color: Theme.surfaceText
                            font.family: Theme.fontSans
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: win.muted ? "Muted" : `${win.volumePct}%`
                            color: win.muted ? Theme.textMuted : Theme.surfaceVariantText
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            font.weight: Font.Medium
                        }

                        Rectangle {
                            width: muteLbl.implicitWidth + 12
                            height: 22
                            radius: Theme.pillRadius
                            color: win.muted ? Theme.withAlpha(Theme.error, 0.2) : Theme.surfaceContainerHigh

                            Text {
                                id: muteLbl
                                anchors.centerIn: parent
                                text: win.muted ? "Unmute" : "Mute"
                                color: win.muted ? Theme.error : Theme.surfaceText
                                font.family: Theme.fontSans
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (win.sink && win.sink.audio)
                                        win.sink.audio.muted = !win.sink.audio.muted;
                                }
                            }
                        }
                    }
                }

                Item {
                    id: volTrack
                    width: parent.width
                    height: 22

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 8
                        radius: Theme.pillRadius
                        color: Theme.surfaceContainerHighest

                        Rectangle {
                            height: parent.height
                            width: Math.max(8, parent.width * Math.min(1.0, (win.muted ? 0 : win.volumePct) / 100.0))
                            radius: Theme.pillRadius
                            color: win.muted ? Theme.textMuted : Theme.primary
                        }
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        x: Math.max(0, Math.min(parent.width - width, parent.width * Math.min(1.0, (win.muted ? 0 : win.volumePct) / 100.0) - width / 2))
                        width: 16
                        height: 16
                        radius: Theme.pillRadius
                        color: win.muted ? Theme.textMuted : Theme.primary
                        border.width: 2
                        border.color: Theme.surfaceContainer
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onPressed: (e) => win.setVolume((e.x / width) * 100)
                        onPositionChanged: (e) => {
                            if (pressed) win.setVolume((e.x / width) * 100);
                        }
                        onWheel: (w) => win.setVolume(win.volumePct + (w.angleDelta.y > 0 ? 5 : -5))
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            Rectangle {
                width: parent.width
                height: 30
                radius: Theme.radiusS
                color: settingsMouse.containsMouse ? Theme.surfaceContainerHigh : Theme.surfaceContainerLow
                border.width: 1
                border.color: Theme.borderSubtle

                Row {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰒓"
                        color: Theme.primary
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "dashq Settings"
                        color: Theme.surfaceText
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }

                MouseArea {
                    id: settingsMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: PopupState.requestSettings("appearance")
                }
            }
        }
    }
}
