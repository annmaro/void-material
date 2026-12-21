import QtQuick
import Quickshell
import "../../../Common"
import ".."

BarPill {
    id: root

    interactive: true
    active: PopupState.activePopup === "clock"
    hovered: mouse.containsMouse

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: Qt.formatDateTime(clock.date, "ddd, d MMM  HH:mm")
        color: Theme.surfaceText
        font.family: Theme.fontSans
        font.pixelSize: BarMetrics.widgetFontSize
        font.weight: Font.DemiBold
    }

    overlay: MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: PopupState.hoverEnterPill("clock")
        onExited: PopupState.hoverLeavePill("clock")
        onClicked: PopupState.togglePin("clock")
    }
}
