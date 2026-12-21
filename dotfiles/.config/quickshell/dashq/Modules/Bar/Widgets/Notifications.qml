import QtQuick
import "../../../Common"
import "../../../Services"
import ".."

BarPill {
    id: root

    interactive: true
    active: PopupState.activePopup === "notifications"
    hovered: mouse.containsMouse

    Text {
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: NotificationService.count > 0 ? "󰂞" : "󰂚"
        color: NotificationService.count > 0 ? Theme.primary : Theme.surfaceVariantText
        font.family: Theme.fontMono
        font.pixelSize: BarMetrics.iconSize
    }

    Text {
        visible: NotificationService.count > 0
        anchors.verticalCenter: parent.verticalCenter
        verticalAlignment: Text.AlignVCenter
        text: String(NotificationService.count)
        color: Theme.surfaceText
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
        onEntered: PopupState.hoverEnterPill("notifications")
        onExited: PopupState.hoverLeavePill("notifications")
        onClicked: (event) => {
            if (event.button === Qt.RightButton) {
                if (NotificationService.count > 0) {
                    if (PopupState.activePopup === "notifications")
                        NotificationService.clearRequested();
                    else
                        NotificationService.clearAll();
                }
                return;
            }
            PopupState.togglePin("notifications");
        }
    }
}
