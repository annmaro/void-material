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
            leftMargin: BarMetrics.floating ? 0 : 12
            verticalCenter: parent.verticalCenter
        }
        spacing: BarMetrics.floating ? BarMetrics.pillSpacing : 6

        // Void Linux logo at the beginning of left widgets
        Text {
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: ""
            color: Theme.primary
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.iconSize + 2
            rightPadding: 2
        }

        Text {
            visible: leftRepeater.count > 0
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: "|"
            color: BarMetrics.separatorColor
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.widgetFontSize
        }

        Repeater {
            id: leftRepeater
            model: barWindow.leftWidgetsModel
            delegate: Row {
                id: leftItemWrap
                required property int index
                required property var modelData
                readonly property bool isWorkspace: String(modelData) === "workspaces"
                readonly property bool itemShown: leftLoader.item ? leftLoader.item.shown : false
                readonly property bool prevWasWorkspace: {
                    if (index <= 0) return false;
                    const prev = leftRepeater.itemAt(index - 1);
                    return prev ? prev.isWorkspace : false;
                }
                visible: itemShown
                spacing: 4
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    visible: !leftItemWrap.isWorkspace && leftItemWrap.prevWasWorkspace
                    anchors.verticalCenter: parent.verticalCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "|"
                    color: BarMetrics.separatorColor
                    font.family: Theme.fontMono
                    font.pixelSize: BarMetrics.widgetFontSize
                    rightPadding: 2
                }

                Text {
                    visible: !leftItemWrap.isWorkspace && (leftItemWrap.index === 0 || leftItemWrap.prevWasWorkspace)
                    anchors.verticalCenter: parent.verticalCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "["
                    color: BarMetrics.bracketColor
                    font.family: Theme.fontMono
                    font.pixelSize: BarMetrics.widgetFontSize
                    font.weight: Font.Bold
                }

                Loader {
                    id: leftLoader
                    anchors.verticalCenter: parent.verticalCenter
                    sourceComponent: barWindow.widgetComponent(leftItemWrap.modelData)
                }

                Text {
                    visible: {
                        if (leftItemWrap.isWorkspace) return false;
                        for (let i = leftItemWrap.index + 1; i < leftRepeater.count; i++) {
                            const next = leftRepeater.itemAt(i);
                            if (next && next.itemShown && !next.isWorkspace)
                                return false;
                        }
                        return true;
                    }
                    anchors.verticalCenter: parent.verticalCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "]"
                    color: BarMetrics.bracketColor
                    font.family: Theme.fontMono
                    font.pixelSize: BarMetrics.widgetFontSize
                    font.weight: Font.Bold
                }
            }
        }
    }

    // Center section
    Row {
        id: centerSection
        anchors.centerIn: parent
        spacing: BarMetrics.floating ? BarMetrics.pillSpacing : 6

        Repeater {
            model: barWindow.centerWidgetsModel
            delegate: Loader {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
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
            rightMargin: BarMetrics.floating ? 0 : 12
            verticalCenter: parent.verticalCenter
        }
        spacing: 2

        readonly property bool hasVisibleRight: {
            for (let i = 0; i < rightRepeater.count; i++) {
                const it = rightRepeater.itemAt(i);
                if (it && it.itemShown)
                    return true;
            }
            return false;
        }

        Text {
            visible: rightSection.hasVisibleRight
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: "["
            color: BarMetrics.bracketColor
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.widgetFontSize
            font.weight: Font.Bold
            rightPadding: 2
        }

        Repeater {
            id: rightRepeater
            model: barWindow.rightWidgetsModel
            delegate: Row {
                id: rightItemWrap
                required property int index
                required property var modelData
                readonly property bool itemShown: rightLoader.item ? rightLoader.item.shown : false
                readonly property bool showSep: {
                    if (!itemShown) return false;
                    for (let i = 0; i < rightItemWrap.index; i++) {
                        const prev = rightRepeater.itemAt(i);
                        if (prev && prev.itemShown)
                            return true;
                    }
                    return false;
                }
                visible: itemShown
                spacing: 2
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    visible: rightItemWrap.showSep
                    anchors.verticalCenter: parent.verticalCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "/"
                    color: BarMetrics.separatorColor
                    font.family: Theme.fontMono
                    font.pixelSize: BarMetrics.widgetFontSize
                    leftPadding: 2
                    rightPadding: 2
                }

                Loader {
                    id: rightLoader
                    anchors.verticalCenter: parent.verticalCenter
                    sourceComponent: barWindow.widgetComponent(rightItemWrap.modelData)
                }
            }
        }

        Text {
            visible: rightSection.hasVisibleRight
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: Text.AlignVCenter
            text: "]"
            color: BarMetrics.bracketColor
            font.family: Theme.fontMono
            font.pixelSize: BarMetrics.widgetFontSize
            font.weight: Font.Bold
            leftPadding: 2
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
