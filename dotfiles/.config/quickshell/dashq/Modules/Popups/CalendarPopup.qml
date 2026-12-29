import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../Common"
import "../Bar"

PanelWindow {
    id: win

    readonly property bool isOpen: PopupState.activePopup === "clock"
    readonly property bool isBottom: BarMetrics.position === "bottom"

    property int viewYear: new Date().getFullYear()
    property int viewMonth: new Date().getMonth() // 0-11
    property date today: new Date()

    readonly property int padX: 16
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
    }

    margins {
        top: !isBottom ? Math.max(0, BarMetrics.barHeight + BarMetrics.outerMargin + 6 - padTop) : 0
        bottom: isBottom ? Math.max(0, BarMetrics.barHeight + BarMetrics.outerMargin + 6 - padBottom) : 0
    }

    implicitWidth: 380 + padX * 2
    implicitHeight: card.implicitHeight + padTop + padBottom

    onIsOpenChanged: {
        if (isOpen) {
            const now = new Date();
            today = now;
            viewYear = now.getFullYear();
            viewMonth = now.getMonth();
        }
    }

    function prevMonth() {
        if (viewMonth === 0) {
            viewMonth = 11;
            viewYear -= 1;
        } else {
            viewMonth -= 1;
        }
    }

    function nextMonth() {
        if (viewMonth === 11) {
            viewMonth = 0;
            viewYear += 1;
        } else {
            viewMonth += 1;
        }
    }

    readonly property string monthTitle: {
        const d = new Date(viewYear, viewMonth, 1);
        return Qt.formatDate(d, "MMMM yyyy");
    }

    readonly property var calendarCells: {
        const first = new Date(viewYear, viewMonth, 1);
        const startDay = first.getDay(); // 0=Sun..6=Sat
        const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate();
        const prevMonthDays = new Date(viewYear, viewMonth, 0).getDate();
        const cells = [];

        for (let i = startDay - 1; i >= 0; i--) {
            cells.push({
                day: prevMonthDays - i,
                inMonth: false,
                isToday: false
            });
        }
        for (let d = 1; d <= daysInMonth; d++) {
            const isT = (viewYear === today.getFullYear() &&
                         viewMonth === today.getMonth() &&
                         d === today.getDate());
            cells.push({
                day: d,
                inMonth: true,
                isToday: isT
            });
        }
        while (cells.length < 42) {
            cells.push({
                day: cells.length - startDay - daysInMonth + 1,
                inMonth: false,
                isToday: false
            });
        }
        return cells;
    }

    Rectangle {
        id: card
        x: win.padX
        y: win.padTop
        width: parent.width - win.padX * 2
        implicitHeight: body.implicitHeight + 40
        radius: Theme.radiusXL
        color: BarMetrics.popupFill
        border.width: 1
        border.color: Theme.borderSubtle
        opacity: motion.opacityValue
        transform: [
            Scale {
                origin.x: card.width / 2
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
                if (hovered) PopupState.hoverEnterPopup("clock");
                else PopupState.hoverLeavePopup("clock");
            }
        }

        Column {
            id: body
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 20
            spacing: 16

            // Today header
            Item {
                width: parent.width
                height: todayCol.implicitHeight

                Column {
                    id: todayCol
                    anchors.left: parent.left
                    spacing: 4

                    Text {
                        text: Qt.formatDateTime(win.today, "hh:mm AP")
                        color: Theme.primary
                        font.family: Theme.fontSans
                        font.pixelSize: 28
                        font.weight: Font.Bold
                    }

                    Text {
                        text: Qt.formatDate(win.today, "dddd, d MMMM yyyy")
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontSans
                        font.pixelSize: 14
                        font.weight: Font.Medium
                    }
                }
            }

            // Divider
            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            // Month navigation
            Item {
                width: parent.width
                height: 36

                Rectangle {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    height: 34
                    radius: Theme.pillRadius
                    color: prevMouse.containsMouse ? Theme.surfaceContainerHigh : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "󰅁"
                        color: Theme.surfaceText
                        font.family: Theme.fontMono
                        font.pixelSize: 20
                    }

                    MouseArea {
                        id: prevMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.prevMonth()
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: win.monthTitle
                    color: Theme.surfaceText
                    font.family: Theme.fontSans
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    height: 34
                    radius: Theme.pillRadius
                    color: nextMouse.containsMouse ? Theme.surfaceContainerHigh : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "󰅂"
                        color: Theme.surfaceText
                        font.family: Theme.fontMono
                        font.pixelSize: 20
                    }

                    MouseArea {
                        id: nextMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.nextMonth()
                    }
                }
            }

            // Weekday labels
            Grid {
                width: parent.width
                columns: 7
                columnSpacing: 0

                Repeater {
                    model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
                    delegate: Item {
                        required property string modelData
                        width: Math.floor(body.width / 7)
                        height: 28

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: Theme.textMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }

            // Days grid
            Grid {
                width: parent.width
                columns: 7
                columnSpacing: 0
                rowSpacing: 6

                Repeater {
                    model: win.calendarCells
                    delegate: Item {
                        required property var modelData
                        width: Math.floor(body.width / 7)
                        height: 40

                        Rectangle {
                            anchors.centerIn: parent
                            width: 36
                            height: 36
                            radius: Theme.pillRadius
                            color: modelData.isToday
                                ? Theme.primary
                                : (dayMouse.containsMouse && modelData.inMonth ? Theme.surfaceContainerHigh : "transparent")

                            Text {
                                anchors.centerIn: parent
                                text: String(modelData.day)
                                color: {
                                    if (modelData.isToday) return Theme.primaryText;
                                    if (!modelData.inMonth) return Theme.withAlpha(Theme.surfaceVariantText, 0.35);
                                    return Theme.surfaceText;
                                }
                                font.family: Theme.fontSans
                                font.pixelSize: 15
                                font.weight: modelData.isToday ? Font.Bold : Font.Medium
                            }

                            MouseArea {
                                id: dayMouse
                                anchors.fill: parent
                                hoverEnabled: true
                            }
                        }
                    }
                }
            }
        }
    }
}
