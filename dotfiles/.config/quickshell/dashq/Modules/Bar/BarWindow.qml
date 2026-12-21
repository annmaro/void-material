import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../Common"
import "Widgets"

PanelWindow {
    id: barWindow

    required property var leftWidgetsModel
    required property var centerWidgetsModel
    required property var rightWidgetsModel

    readonly property bool isBottom: BarMetrics.position === "bottom"

    visible: SessionData.barVisible
    color: "transparent"

    WlrLayershell.namespace: "dashq"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: !isBottom
        bottom: isBottom
        left: true
        right: true
    }

    margins {
        top: (!isBottom && BarMetrics.floating) ? BarMetrics.outerMargin : 0
        bottom: (isBottom && BarMetrics.floating) ? BarMetrics.outerMargin : 0
        left: BarMetrics.floating ? BarMetrics.outerMargin : 0
        right: BarMetrics.floating ? BarMetrics.outerMargin : 0
    }

    implicitHeight: BarMetrics.barHeight
    exclusiveZone: BarMetrics.barHeight + BarMetrics.outerMargin

    // Floating mode: gaps between pill sections are click-through (mirrors dux-shell DBarWindow).
    mask: Region {
        Region { item: BarMetrics.floating ? leftSection : fullBarHitbox }
        Region { item: BarMetrics.floating ? centerSection : null }
        Region { item: BarMetrics.floating ? rightSection : null }
    }

    Item {
        id: fullBarHitbox
        anchors.fill: parent
    }

    // Full-width backdrop only when floating is false
    Rectangle {
        anchors.fill: parent
        visible: !BarMetrics.floating
        color: BarMetrics.pillFill
        border.width: 0

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: !barWindow.isBottom ? parent.bottom : undefined
            anchors.top: barWindow.isBottom ? parent.top : undefined
            height: 1
            color: BarMetrics.pillBorder
        }
    }

    function widgetComponent(widgetId) {
        switch (String(widgetId)) {
        case "workspaces":   return workspacesComp;
        case "focusedApp":   return focusedAppComp;
        case "clock":        return clockComp;
        case "media":        return mediaComp;
        case "network":      return networkComp;
        case "audio":        return audioComp;
        case "brightness":   return brightnessComp;
        case "controls":     return controlsComp;
        case "sysinfo":      return sysinfoComp;
        case "weather":      return weatherComp;
        case "battery":      return batteryComp;
        case "systemTray":   return systemTrayComp;
        case "notifications": return notificationsComp;
        default:             return null;
        }
    }

    // Left section
    Row {
        id: leftSection
        anchors {
            left: parent.left
            leftMargin: BarMetrics.floating ? 0 : BarMetrics.outerMargin
            verticalCenter: parent.verticalCenter
        }
        spacing: BarMetrics.pillSpacing

        Repeater {
            model: barWindow.leftWidgetsModel
            delegate: Loader {
                required property var modelData
                sourceComponent: barWindow.widgetComponent(modelData)
                visible: item ? item.shown : false
            }
        }
    }

    // Center section
    Row {
        id: centerSection
        anchors.centerIn: parent
        spacing: BarMetrics.pillSpacing

        Repeater {
            model: barWindow.centerWidgetsModel
            delegate: Loader {
                required property var modelData
                sourceComponent: barWindow.widgetComponent(modelData)
                visible: item ? item.shown : false
            }
        }
    }

    // Right section
    Row {
        id: rightSection
        anchors {
            right: parent.right
            rightMargin: BarMetrics.floating ? 0 : BarMetrics.outerMargin
            verticalCenter: parent.verticalCenter
        }
        spacing: BarMetrics.pillSpacing

        Repeater {
            model: barWindow.rightWidgetsModel
            delegate: Loader {
                required property var modelData
                sourceComponent: barWindow.widgetComponent(modelData)
                visible: item ? item.shown : false
            }
        }
    }

    Component { id: workspacesComp; Workspaces { barScreen: barWindow.screen } }
    Component { id: focusedAppComp; FocusedApp {} }
    Component { id: clockComp; Clock {} }
    Component { id: mediaComp; Media {} }
    Component { id: networkComp; Network {} }
    Component { id: audioComp; Audio {} }
    Component { id: brightnessComp; Brightness {} }
    Component { id: controlsComp; Controls {} }
    Component { id: sysinfoComp; SysInfo {} }
    Component { id: weatherComp; Weather {} }
    Component { id: batteryComp; Battery {} }
    Component { id: systemTrayComp; SystemTray { hostWindow: barWindow } }
    Component { id: notificationsComp; Notifications {} }
}
