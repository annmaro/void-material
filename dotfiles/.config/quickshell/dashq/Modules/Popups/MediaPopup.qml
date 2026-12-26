import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Mpris
import "../../Common"
import "../Bar"

PanelWindow {
    id: win

    readonly property bool isOpen: PopupState.activePopup === "media"
    readonly property bool isBottom: BarMetrics.position === "bottom"

    readonly property var player: {
        const list = Mpris.players.values;
        if (!list || list.length === 0)
            return null;
        for (let i = 0; i < list.length; i++) {
            if (list[i].isPlaying)
                return list[i];
        }
        return list[0];
    }

    readonly property bool isPlaying: player ? player.isPlaying : false
    readonly property string trackTitle: {
        if (!player)
            return "Nothing playing";
        return player.trackTitle || player.identity || "Unknown track";
    }
    readonly property string trackArtist: player ? (player.trackArtist || "") : ""
    readonly property string artUrl: player ? (player.trackArtUrl || "") : ""
    readonly property real trackLength: (player && player.length > 0) ? player.length : 0

    property real displayPosition: 0
    property bool seeking: false
    property real seekFraction: 0
    property real wavePhase: 0
    property real waveAmplitude: isPlaying ? 2.8 : 0

    readonly property real effectivePosition: seeking
        ? seekFraction * trackLength
        : Math.max(0, trackLength > 0 ? Math.min(displayPosition, trackLength) : displayPosition)

    readonly property real progress: {
        if (seeking)
            return Math.max(0, Math.min(1, seekFraction));
        if (trackLength <= 0)
            return 0;
        return Math.max(0, Math.min(1, effectivePosition / trackLength));
    }

    visible: isOpen && player !== null
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.namespace: "dashq-popup"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    readonly property real screenW: win.screen ? win.screen.width : 0
    readonly property real edgePad: BarMetrics.floating ? BarMetrics.outerMargin : 8
    readonly property real anchorCenterX: PopupState.anchorX("media")
    readonly property real targetLeft: {
        if (anchorCenterX < 0)
            return screenW > 0 ? Math.round((screenW - implicitWidth) / 2) : edgePad;
        const ideal = anchorCenterX - implicitWidth / 2;
        const maxLeft = screenW > 0 ? Math.max(edgePad, screenW - implicitWidth - edgePad) : ideal;
        return Math.round(Math.max(edgePad, Math.min(ideal, maxLeft)));
    }

    anchors {
        top: !isBottom
        bottom: isBottom
        left: true
    }

    margins {
        top: !isBottom ? BarMetrics.barHeight + BarMetrics.outerMargin + 6 : 0
        bottom: isBottom ? BarMetrics.barHeight + BarMetrics.outerMargin + 6 : 0
        left: targetLeft
    }

    implicitWidth: 400
    implicitHeight: card.implicitHeight

    function formatTime(secs) {
        if (!isFinite(secs) || secs < 0)
            return "0:00";
        const total = Math.floor(secs);
        const h = Math.floor(total / 3600);
        const m = Math.floor((total % 3600) / 60);
        const s = total % 60;
        const sStr = s < 10 ? `0${s}` : String(s);
        if (h > 0) {
            const mStr = m < 10 ? `0${m}` : String(m);
            return `${h}:${mStr}:${sStr}`;
        }
        return `${m}:${sStr}`;
    }

    function syncPosition() {
        if (player && isFinite(player.position) && player.position >= 0)
            displayPosition = player.position;
        else
            displayPosition = 0;
    }

    onPlayerChanged: syncPosition()
    onIsOpenChanged: {
        if (isOpen)
            syncPosition();
    }

    Behavior on waveAmplitude {
        NumberAnimation {
            duration: 240
            easing.type: Easing.OutCubic
        }
    }

    onWaveAmplitudeChanged: progressCanvas.requestPaint()
    onProgressChanged: progressCanvas.requestPaint()

    Timer {
        interval: 250
        running: win.isOpen && win.player !== null
        repeat: true
        onTriggered: {
            if (!win.seeking) {
                win.syncPosition();
                progressCanvas.requestPaint();
            }
        }
    }

    Timer {
        interval: 33
        running: win.isOpen && win.isPlaying && win.player !== null
        repeat: true
        onTriggered: {
            win.wavePhase = (win.wavePhase + 0.14) % (Math.PI * 2);
            progressCanvas.requestPaint();
        }
    }

    Rectangle {
        id: card
        width: parent.width
        implicitHeight: 136
        radius: Theme.radiusXL
        color: Theme.withAlpha(Theme.surfaceContainer, 0.86)
        border.width: 1
        border.color: Theme.borderSubtle

        HoverHandler {
            onHoveredChanged: {
                if (hovered) PopupState.hoverEnterPopup("media");
                else PopupState.hoverLeavePopup("media");
            }
        }

        // Album art (square rounded thumbnail on the left)
        ClippingRectangle {
            id: artBox
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: 14
            width: height
            radius: Theme.radiusM
            color: Theme.surfaceContainerHigh

            Text {
                anchors.centerIn: parent
                visible: coverImg.status !== Image.Ready
                text: "󰝚"
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: 34
            }

            Image {
                id: coverImg
                anchors.fill: parent
                source: win.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
                cache: true
            }
        }

        // Right content area
        Item {
            anchors.left: artBox.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.top: artBox.top
            anchors.bottom: artBox.bottom

            // Upper row: title / artist / time + squircle play/pause button
            Item {
                id: infoRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: controlsRow.top
                anchors.bottomMargin: 6

                Column {
                    anchors.left: parent.left
                    anchors.right: playBtn.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        width: parent.width
                        text: win.trackTitle
                        color: Theme.surfaceText
                        font.family: Theme.fontSans
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    Text {
                        width: parent.width
                        visible: win.trackArtist.length > 0
                        text: win.trackArtist
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.Normal
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    Text {
                        width: parent.width
                        visible: win.trackLength > 0 || win.effectivePosition > 0
                        topPadding: 4
                        text: win.trackLength > 0
                            ? `${win.formatTime(win.effectivePosition)} / ${win.formatTime(win.trackLength)}`
                            : win.formatTime(win.effectivePosition)
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }

                Rectangle {
                    id: playBtn
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 44
                    height: 44
                    radius: win.isPlaying ? 14 : 22
                    color: playMouse.containsMouse
                        ? Theme.primary
                        : Theme.withAlpha(Theme.primary, 0.82)

                    Behavior on radius {
                        NumberAnimation {
                            duration: Anims.fastSpatialMs
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Anims.curves.fastSpatial
                        }
                    }

                    Behavior on color {
                        ColorAnimation { duration: Anims.fastEffectsMs }
                    }

                    Text {
                        anchors.centerIn: parent
                        anchors.horizontalCenterOffset: win.isPlaying ? 0 : 1
                        text: win.isPlaying ? "󰏤" : "󰐊"
                        color: Theme.primaryText
                        font.family: Theme.fontMono
                        font.pixelSize: 20
                    }

                    MouseArea {
                        id: playMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (win.player && win.player.canTogglePlaying)
                                win.player.togglePlaying();
                        }
                    }
                }
            }

            // Bottom row: prev | wavy progress bar | next
            Item {
                id: controlsRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 26

                Rectangle {
                    id: prevBtn
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 24
                    radius: Theme.pillRadius
                    color: prevMouse.containsMouse && win.player && win.player.canGoPrevious
                        ? Theme.withAlpha(Theme.surfaceContainerHighest, 0.7)
                        : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "󰒮"
                        color: (win.player && win.player.canGoPrevious)
                            ? Theme.surfaceVariantText
                            : Theme.withAlpha(Theme.surfaceVariantText, 0.35)
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: prevMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: (win.player && win.player.canGoPrevious) ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            if (win.player && win.player.canGoPrevious)
                                win.player.previous();
                        }
                    }
                }

                Item {
                    id: seekBar
                    anchors.left: prevBtn.right
                    anchors.right: nextBtn.left
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    height: 24

                    Canvas {
                        id: progressCanvas
                        anchors.fill: parent
                        antialiasing: true

                        onPaint: {
                            const ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);

                            const w = width;
                            const h = height;
                            const cy = h / 2;
                            const padX = 2;
                            const endDotRadius = 2.2;
                            const endDotX = w - endDotRadius - 1;
                            const usableW = Math.max(1, endDotX - padX);
                            const gap = 7;

                            const thumbX = padX + usableW * win.progress;
                            const activeColor = Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.92);
                            const trackColor = Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.28);

                            // Elapsed wavy line
                            const activeEnd = thumbX - gap;
                            if (activeEnd > padX) {
                                const wavelength = 24;
                                const amp = win.waveAmplitude;
                                ctx.beginPath();
                                ctx.strokeStyle = activeColor;
                                ctx.lineWidth = 3.2;
                                ctx.lineCap = "round";
                                ctx.lineJoin = "round";

                                const step = 1.5;
                                let first = true;
                                for (let x = padX; x <= activeEnd; x += step) {
                                    const y = cy + Math.sin(((x - padX) / wavelength) * Math.PI * 2 - win.wavePhase) * amp;
                                    if (first) {
                                        ctx.moveTo(x, y);
                                        first = false;
                                    } else {
                                        ctx.lineTo(x, y);
                                    }
                                }
                                const yEnd = cy + Math.sin(((activeEnd - padX) / wavelength) * Math.PI * 2 - win.wavePhase) * amp;
                                ctx.lineTo(activeEnd, yEnd);
                                ctx.stroke();
                            }

                            // Remaining straight track
                            const trackStart = thumbX + gap;
                            if (trackStart < endDotX) {
                                ctx.beginPath();
                                ctx.strokeStyle = trackColor;
                                ctx.lineWidth = 2.4;
                                ctx.lineCap = "round";
                                ctx.moveTo(trackStart, cy);
                                ctx.lineTo(endDotX, cy);
                                ctx.stroke();
                            }

                            // End stop dot
                            ctx.beginPath();
                            ctx.fillStyle = activeColor;
                            ctx.arc(endDotX, cy, endDotRadius, 0, Math.PI * 2);
                            ctx.fill();

                            // Vertical rounded thumb handle
                            const thumbW = 3.2;
                            const thumbH = 18;
                            const tx = thumbX - thumbW / 2;
                            const ty = cy - thumbH / 2;
                            const tr = thumbW / 2;
                            ctx.beginPath();
                            ctx.fillStyle = activeColor;
                            ctx.roundedRect(tx, ty, thumbW, thumbH, tr, tr);
                            ctx.fill();
                        }
                    }

                    MouseArea {
                        id: seekMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: (win.player && win.player.canSeek && win.trackLength > 0)
                            ? Qt.PointingHandCursor
                            : Qt.ArrowCursor

                        function fractionFor(mx) {
                            const padX = 2;
                            const endDotX = width - 3.2;
                            const usableW = Math.max(1, endDotX - padX);
                            return Math.max(0, Math.min(1, (mx - padX) / usableW));
                        }

                        onPressed: (mouse) => {
                            if (!win.player || !win.player.canSeek || win.trackLength <= 0)
                                return;
                            win.seeking = true;
                            win.seekFraction = fractionFor(mouse.x);
                        }
                        onPositionChanged: (mouse) => {
                            if (win.seeking)
                                win.seekFraction = fractionFor(mouse.x);
                        }
                        onReleased: (mouse) => {
                            if (!win.seeking)
                                return;
                            const frac = fractionFor(mouse.x);
                            win.seekFraction = frac;
                            if (win.player && win.player.canSeek && win.trackLength > 0) {
                                const target = frac * win.trackLength;
                                win.player.position = target;
                                win.displayPosition = target;
                            }
                            win.seeking = false;
                        }
                        onCanceled: {
                            win.seeking = false;
                        }
                    }
                }

                Rectangle {
                    id: nextBtn
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 24
                    radius: Theme.pillRadius
                    color: nextMouse.containsMouse && win.player && win.player.canGoNext
                        ? Theme.withAlpha(Theme.surfaceContainerHighest, 0.7)
                        : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "󰒭"
                        color: (win.player && win.player.canGoNext)
                            ? Theme.surfaceVariantText
                            : Theme.withAlpha(Theme.surfaceVariantText, 0.35)
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: nextMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: (win.player && win.player.canGoNext) ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            if (win.player && win.player.canGoNext)
                                win.player.next();
                        }
                    }
                }
            }
        }
    }
}
