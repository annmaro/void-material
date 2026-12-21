import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../../../Common"
import ".."

BarPill {
    id: root

    required property var hostWindow
    shown: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items

        delegate: Item {
            id: trayEntry
            required property SystemTrayItem modelData

            width: BarMetrics.iconSize + 4
            height: BarMetrics.iconSize + 4
            anchors.verticalCenter: parent.verticalCenter

            IconImage {
                anchors.centerIn: parent
                width: BarMetrics.iconSize
                height: BarMetrics.iconSize
                source: trayEntry.modelData.icon
                asynchronous: true
            }

            QsMenuAnchor {
                id: menuAnchor
                menu: trayEntry.modelData.menu
                anchor.window: root.hostWindow
                anchor.item: trayEntry
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (event) => {
                    if (event.button === Qt.RightButton) {
                        if (trayEntry.modelData.hasMenu) {
                            menuAnchor.open();
                        } else {
                            trayEntry.modelData.secondaryActivate();
                        }
                    } else if (event.button === Qt.MiddleButton) {
                        trayEntry.modelData.secondaryActivate();
                    } else {
                        if (trayEntry.modelData.onlyMenu && trayEntry.modelData.hasMenu) {
                            menuAnchor.open();
                        } else {
                            trayEntry.modelData.activate();
                        }
                    }
                }
            }
        }
    }
}
