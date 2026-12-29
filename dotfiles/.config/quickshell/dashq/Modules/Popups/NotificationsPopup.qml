import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../Common"
import "../../Services"
import "../Bar"

PanelWindow {
    id: win

    readonly property bool isOpen: PopupState.activePopup === "notifications"
    readonly property bool isBottom: BarMetrics.position === "bottom"
    property bool clearingAll: false

    readonly property int padLeft: 18
    readonly property int padRight: 4
    readonly property int padTop: 18
    readonly property int padBottom: 24

    PopupMotion {
        id: motion
        open: win.isOpen
        isBottom: win.isBottom
    }

    visible: motion.windowVisible
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.namespace: "dashq-popup"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: !isBottom
        bottom: isBottom
        right: true
    }

    margins {
        top: !isBottom ? Math.max(0, BarMetrics.barHeight + BarMetrics.outerMargin + 6 - padTop) : 0
        bottom: isBottom ? Math.max(0, BarMetrics.barHeight + BarMetrics.outerMargin + 6 - padBottom) : 0
        right: Math.max(0, (BarMetrics.floating ? BarMetrics.outerMargin : 8) - padRight)
    }

    implicitWidth: 348 + padLeft + padRight
    implicitHeight: card.implicitHeight + padTop + padBottom

    onIsOpenChanged: {
        if (isOpen) {
            clearingAll = false;
            NotificationService.refresh();
        }
    }

    function startClearAll() {
        if (clearingAll || NotificationService.count === 0)
            return;
        clearingAll = true;
        const count = NotificationService.count;
        const staggerMs = 45;
        const animMs = 240;
        clearFinishTimer.interval = Math.min(count, 8) * staggerMs + animMs;
        clearFinishTimer.restart();
    }

    Timer {
        id: clearFinishTimer
        repeat: false
        onTriggered: {
            NotificationService.clearAll();
            win.clearingAll = false;
        }
    }

    Connections {
        target: NotificationService
        function onClearRequested() {
            win.startClearAll();
        }
    }

    Rectangle {
        id: card
        x: win.padLeft
        y: win.padTop
        width: parent.width - win.padLeft - win.padRight
        implicitHeight: body.implicitHeight + 32
        radius: Theme.radiusXL
        color: BarMetrics.popupFill
        border.width: 1
        border.color: Theme.borderSubtle
        clip: true
        opacity: motion.opacityValue
        transform: [
            Scale {
                origin.x: card.width
                origin.y: win.isBottom ? card.height : 0
                xScale: Math.max(0.0, motion.scaleValue)
                yScale: Math.max(0.0, motion.scaleValue)
            },
            Translate {
                y: motion.translateY
            }
        ]

        HoverHandler {
            enabled: win.isOpen
            onHoveredChanged: {
                if (hovered) PopupState.hoverEnterPopup("notifications");
                else PopupState.hoverLeavePopup("notifications");
            }
        }

        Column {
            id: body
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 16
            spacing: 12

            // Header row
            Item {
                width: parent.width
                height: 28

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: NotificationService.count > 0 ? "󰂞" : "󰂚"
                        color: Theme.primary
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: NotificationService.count > 0
                            ? `Notifications (${NotificationService.count})`
                            : "Notifications"
                        color: Theme.surfaceText
                        font.family: Theme.fontSans
                        font.pixelSize: 14
                        font.weight: Font.Bold
                    }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    visible: NotificationService.count > 0
                    width: clearLabel.implicitWidth + 18
                    height: 26
                    radius: Theme.pillRadius
                    color: clearMouse.containsMouse
                        ? Theme.withAlpha(Theme.error, 0.24)
                        : Theme.withAlpha(Theme.error, 0.12)
                    border.width: 1
                    border.color: Theme.withAlpha(Theme.error, 0.45)

                    Text {
                        id: clearLabel
                        anchors.centerIn: parent
                        text: "Clear"
                        color: Theme.error
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.startClearAll()
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            // Empty state
            Text {
                visible: NotificationService.count === 0
                anchors.horizontalCenter: parent.horizontalCenter
                topPadding: 14
                bottomPadding: 14
                text: "No notifications today"
                color: Theme.textMuted
                font.family: Theme.fontSans
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            // Scrollable notifications list
            Flickable {
                visible: NotificationService.count > 0
                width: parent.width
                height: Math.min(notifCol.implicitHeight, 400)
                contentWidth: width
                contentHeight: notifCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: notifCol
                    width: parent.width
                    spacing: 8

                    Repeater {
                        model: NotificationService.notifications

                        delegate: Item {
                            id: entryWrap
                            required property var modelData
                            required property int index

                            property bool dismissing: false
                            property real swipeOffset: 0

                            width: notifCol.width
                            implicitHeight: notifCard.implicitHeight
                            height: implicitHeight
                            clip: false

                            function triggerDismiss() {
                                if (dismissing)
                                    return;
                                dismissing = true;
                                swipeOutAnim.restart();
                            }

                            Connections {
                                target: win
                                function onClearingAllChanged() {
                                    if (win.clearingAll && !entryWrap.dismissing) {
                                        clearDelayTimer.interval = Math.min(entryWrap.index, 8) * 45;
                                        clearDelayTimer.restart();
                                    }
                                }
                            }

                            Timer {
                                id: clearDelayTimer
                                repeat: false
                                onTriggered: {
                                    if (!entryWrap.dismissing) {
                                        entryWrap.dismissing = true;
                                        clearSwipeOutAnim.restart();
                                    }
                                }
                            }

                            ParallelAnimation {
                                id: swipeOutAnim
                                NumberAnimation {
                                    target: notifCard
                                    property: "x"
                                    to: entryWrap.width + 48
                                    duration: 240
                                    easing.type: Easing.OutCubic
                                }
                                NumberAnimation {
                                    target: notifCard
                                    property: "opacity"
                                    to: 0
                                    duration: 220
                                    easing.type: Easing.OutCubic
                                }
                                onFinished: {
                                    NotificationService.remove(entryWrap.modelData.id);
                                }
                            }

                            ParallelAnimation {
                                id: clearSwipeOutAnim
                                NumberAnimation {
                                    target: notifCard
                                    property: "x"
                                    to: entryWrap.width + 48
                                    duration: 240
                                    easing.type: Easing.OutCubic
                                }
                                NumberAnimation {
                                    target: notifCard
                                    property: "opacity"
                                    to: 0
                                    duration: 220
                                    easing.type: Easing.OutCubic
                                }
                            }

                            NumberAnimation {
                                id: snapBackAnim
                                target: notifCard
                                property: "x"
                                to: 0
                                duration: 180
                                easing.type: Easing.OutCubic
                            }

                            NumberAnimation {
                                id: snapOpacityAnim
                                target: notifCard
                                property: "opacity"
                                to: 1
                                duration: 180
                                easing.type: Easing.OutCubic
                            }

                            Rectangle {
                                id: notifCard
                                width: parent.width
                                implicitHeight: cardCol.implicitHeight + 20
                                radius: Theme.radiusM
                                color: Theme.withAlpha(Theme.surfaceContainerHigh, 0.78)
                                border.width: 1
                                border.color: entryWrap.modelData.urgency === 2
                                    ? Theme.withAlpha(Theme.error, 0.65)
                                    : Theme.borderSubtle

                                // Drag-to-swipe right to dismiss
                                MouseArea {
                                    id: swipeArea
                                    anchors.fill: parent
                                    property real startX: 0
                                    property bool dragging: false
                                    cursorShape: dragging ? Qt.ClosedHandCursor : Qt.ArrowCursor

                                    onPressed: (mouse) => {
                                        if (entryWrap.dismissing)
                                            return;
                                        snapBackAnim.stop();
                                        snapOpacityAnim.stop();
                                        startX = mouse.x;
                                        dragging = false;
                                    }

                                    onPositionChanged: (mouse) => {
                                        if (!pressed || entryWrap.dismissing)
                                            return;
                                        const dx = mouse.x - startX;
                                        if (dx > 6)
                                            dragging = true;
                                        if (dragging) {
                                            const clamped = Math.max(0, dx);
                                            notifCard.x = clamped;
                                            notifCard.opacity = Math.max(0.15, 1.0 - (clamped / entryWrap.width));
                                        }
                                    }

                                    onReleased: {
                                        if (entryWrap.dismissing)
                                            return;
                                        if (dragging && notifCard.x > entryWrap.width * 0.35) {
                                            entryWrap.triggerDismiss();
                                        } else {
                                            snapBackAnim.restart();
                                            snapOpacityAnim.restart();
                                        }
                                        dragging = false;
                                    }

                                    onCanceled: {
                                        if (!entryWrap.dismissing) {
                                            snapBackAnim.restart();
                                            snapOpacityAnim.restart();
                                        }
                                        dragging = false;
                                    }
                                }

                                Column {
                                    id: cardCol
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: 10
                                    spacing: 4

                                    Item {
                                        width: parent.width
                                        height: 18

                                        Text {
                                            anchors.left: parent.left
                                            anchors.right: metaRow.left
                                            anchors.rightMargin: 8
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: entryWrap.modelData.app || "System"
                                            textFormat: Text.PlainText
                                            color: entryWrap.modelData.urgency === 2 ? Theme.error : Theme.primary
                                            font.family: Theme.fontSans
                                            font.pixelSize: 11
                                            font.weight: Font.DemiBold
                                            elide: Text.ElideRight
                                        }

                                        Row {
                                            id: metaRow
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: 8

                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: entryWrap.modelData.time || ""
                                                color: Theme.textMuted
                                                font.family: Theme.fontSans
                                                font.pixelSize: 10
                                            }

                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: "󰅖"
                                                color: closeMouse.containsMouse ? Theme.error : Theme.textMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: 13

                                                MouseArea {
                                                    id: closeMouse
                                                    anchors.fill: parent
                                                    anchors.margins: -5
                                                    hoverEnabled: true
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: entryWrap.triggerDismiss()
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        visible: text.length > 0
                                        width: parent.width
                                        text: entryWrap.modelData.summary || ""
                                        textFormat: Text.PlainText
                                        wrapMode: Text.Wrap
                                        color: Theme.surfaceText
                                        font.family: Theme.fontSans
                                        font.pixelSize: 12
                                        font.weight: Font.Bold
                                    }

                                    Text {
                                        visible: text.length > 0
                                        width: parent.width
                                        text: entryWrap.modelData.body || ""
                                        textFormat: Text.PlainText
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 4
                                        elide: Text.ElideRight
                                        color: Theme.surfaceVariantText
                                        font.family: Theme.fontSans
                                        font.pixelSize: 11
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
