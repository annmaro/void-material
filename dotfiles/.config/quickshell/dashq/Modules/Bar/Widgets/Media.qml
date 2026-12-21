import QtQuick
import Quickshell.Services.Mpris
import "../../../Common"
import ".."

BarPill {
    id: root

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

    readonly property string trackLabel: {
        if (!player)
            return "";
        const t = player.trackTitle || "";
        const a = player.trackArtist || "";
        if (t && a)
            return `${a} — ${t}`;
        return t || a || player.identity || "";
    }

    shown: player !== null && trackLabel.length > 0
    interactive: true
    active: player ? player.isPlaying : false
    hovered: mouse.containsMouse

    Text {
        text: root.player && root.player.isPlaying ? "󰏤" : "󰐊"
        color: root.active ? Theme.primary : Theme.surfaceVariantText
        font.family: Theme.fontMono
        font.pixelSize: BarMetrics.iconSize
    }

    Text {
        text: root.trackLabel
        color: Theme.surfaceText
        font.family: Theme.fontSans
        font.pixelSize: BarMetrics.widgetFontSize
        font.weight: Font.Medium
        elide: Text.ElideRight
        maximumLineCount: 1
        width: Math.min(implicitWidth, 180)
    }

    overlay: MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.player && root.player.canTogglePlaying)
                root.player.togglePlaying();
        }
        onWheel: (wheel) => {
            if (!root.player)
                return;
            if (wheel.angleDelta.y > 0 && root.player.canGoNext)
                root.player.next();
            else if (wheel.angleDelta.y < 0 && root.player.canGoPrevious)
                root.player.previous();
        }
    }
}
