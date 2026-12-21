import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../../../Common"
import ".."

BarPill {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property int volumePct: sink && sink.audio ? Math.round(sink.audio.volume * 100) : 0

    interactive: true
    hovered: mouse.containsMouse

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    Text {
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
        text: root.muted ? "Muted" : `${root.volumePct}%`
        color: root.muted ? Theme.textMuted : Theme.surfaceText
        font.family: Theme.fontSans
        font.pixelSize: BarMetrics.widgetFontSize
        font.weight: Font.Medium
    }

    overlay: MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (event) => {
            if (event.button === Qt.RightButton) {
                Quickshell.execDetached(["pavucontrol"]);
                return;
            }
            if (root.sink && root.sink.audio)
                root.sink.audio.muted = !root.sink.audio.muted;
        }
        onWheel: (wheel) => {
            if (!root.sink || !root.sink.audio)
                return;
            const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
            root.sink.audio.volume = Math.max(0.0, Math.min(1.5, root.sink.audio.volume + delta));
        }
    }
}
