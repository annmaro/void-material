import QtQuick
import Quickshell.Wayland
import "../../../Common"
import ".."

BarPill {
    id: root

    readonly property var activeWindow: ToplevelManager.activeToplevel
    readonly property string titleText: {
        if (!activeWindow)
            return "";
        const title = activeWindow.title || activeWindow.appId || "";
        return title.trim();
    }

    shown: titleText.length > 0

    TextMetrics {
        id: titleMetrics
        font: titleLabel.font
        text: root.titleText
    }

    Text {
        id: titleLabel
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: root.titleText
        color: Theme.surfaceText
        font.family: Theme.fontSans
        font.pixelSize: BarMetrics.widgetFontSize
        font.weight: Font.Medium
        elide: Text.ElideRight
        maximumLineCount: 1
        width: Math.min(Math.ceil(titleMetrics.advanceWidth) + 2, 260)
    }
}
