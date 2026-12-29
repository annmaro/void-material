import QtQuick
import Quickshell.Services.Mpris
import "../../../Common"
import ".."

BarPill {
    id: root

    function isMpd(p) {
        if (!p)
            return false;
        const id = (p.identity || "").toLowerCase();
        const bus = (p.dbusName || "").toLowerCase();
        return bus.indexOf("mpd") !== -1 || id.indexOf("music player daemon") !== -1 || id === "mpd";
    }

    readonly property var player: {
        const list = Mpris.players.values;
        if (!list || list.length === 0)
            return null;
        for (let i = 0; i < list.length; i++) {
            if (list[i].isPlaying)
                return list[i];
        }
        for (let i = 0; i < list.length; i++) {
            if (!isMpd(list[i]))
                return list[i];
        }
        return null;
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
    active: PopupState.activePopup === "media" || (player ? player.isPlaying : false)
    hovered: mouse.containsMouse

    Text {
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: root.player && root.player.isPlaying ? "󰏤" : "󰐊"
        color: root.active ? Theme.primary : Theme.surfaceVariantText
        font.family: Theme.fontMono
        font.pixelSize: BarMetrics.iconSize
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: root.trackLabel
        color: Theme.surfaceText
        font.family: Theme.fontSans
        font.pixelSize: BarMetrics.widgetFontSize
        font.weight: Font.Medium
        elide: Text.ElideRight
        maximumLineCount: 1
        width: Math.min(implicitWidth, 180)
    }

    function updateAnchor() {
        const pos = root.mapToItem(null, 0, 0);
        const offsetX = BarMetrics.floating ? BarMetrics.outerMargin : 0;
        PopupState.setAnchorX("media", pos.x + offsetX + root.width / 2);
    }

    overlay: MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onEntered: {
            root.updateAnchor();
            PopupState.hoverEnterPill("media");
        }
        onExited: PopupState.hoverLeavePill("media")
        onClicked: (event) => {
            if (event.button === Qt.MiddleButton) {
                if (root.player && root.player.canTogglePlaying)
                    root.player.togglePlaying();
                return;
            }
            root.updateAnchor();
            PopupState.togglePin("media");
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
