import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../Common"

Item {
    id: root

    // Only capture outside clicks when a popup is explicitly pinned by click/IPC.
    // Hover popups auto-close cleanly on pointer leave without blocking windows.
    PanelWindow {
        visible: PopupState.activePopup.length > 0 && PopupState.pinned
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.namespace: "dashq-backdrop"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        MouseArea {
            anchors.fill: parent
            onClicked: PopupState.close()
        }
    }

    CalendarPopup {}
    MediaPopup {}
    WeatherPopup {}
    ControlsPopup {}
    NotificationsPopup {}
}
