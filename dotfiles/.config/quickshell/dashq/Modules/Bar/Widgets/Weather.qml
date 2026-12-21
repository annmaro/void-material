import QtQuick
import "../../../Common"
import "../../../Services"
import ".."

BarPill {
    id: root

    interactive: true
    active: PopupState.activePopup === "weather"
    hovered: mouse.containsMouse

    Text {
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: WeatherService.icon
        color: WeatherService.loaded ? WeatherService.iconColor : Theme.textMuted
        font.family: Theme.fontMono
        font.pixelSize: BarMetrics.iconSize
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: WeatherService.loaded ? WeatherService.displayTemp : "--°"
        color: WeatherService.loaded ? Theme.surfaceText : Theme.textMuted
        font.family: Theme.fontSans
        font.pixelSize: BarMetrics.widgetFontSize
        font.weight: Font.Medium
    }

    function updateAnchor() {
        const pos = root.mapToItem(null, 0, 0);
        const offsetX = BarMetrics.floating ? BarMetrics.outerMargin : 0;
        PopupState.setAnchorX("weather", pos.x + offsetX + root.width / 2);
    }

    overlay: MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: {
            root.updateAnchor();
            PopupState.hoverEnterPill("weather");
        }
        onExited: PopupState.hoverLeavePill("weather")
        onClicked: {
            root.updateAnchor();
            PopupState.togglePin("weather");
        }
    }
}
