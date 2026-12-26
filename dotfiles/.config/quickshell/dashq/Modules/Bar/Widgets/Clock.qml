import QtQuick
import Quickshell
import "../../../Common"
import ".."

BarPill {
    id: root

    interactive: true
    active: PopupState.activePopup === "clock"
    hovered: mouse.containsMouse

    readonly property string clockFormat: (SettingsData.bar?.clockFormat ?? "ddd, d MMM  HH:mm") || "ddd, d MMM  HH:mm"
    readonly property bool hasSeconds: clockFormat.indexOf("s") >= 0

    SystemClock {
        id: clock
        precision: root.hasSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: Qt.formatDateTime(clock.date, root.clockFormat)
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
