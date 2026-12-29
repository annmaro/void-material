import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../Common"
import "../../Services"
import "../Bar"

PanelWindow {
    id: win

    readonly property bool isOpen: PopupState.activePopup === "weather"
    readonly property bool isBottom: BarMetrics.position === "bottom"
    readonly property color dividerColor: Qt.color(WeatherService.colorDivider)
    readonly property color primaryAccent: Qt.color(WeatherService.colorPrimary)
    readonly property color moonAccent: Qt.color(WeatherService.weatherColors.clear_night)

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

    readonly property real screenW: win.screen ? win.screen.width : 0
    readonly property real edgePad: BarMetrics.floating ? BarMetrics.outerMargin : 8
    readonly property real anchorCenterX: PopupState.anchorX("weather")
    readonly property real cardWidth: 468
    readonly property real targetLeft: {
        if (anchorCenterX < 0)
            return screenW > 0 ? Math.max(edgePad, screenW - cardWidth - edgePad) : edgePad;
        const ideal = anchorCenterX - cardWidth / 2;
        const maxLeft = screenW > 0 ? Math.max(edgePad, screenW - cardWidth - edgePad) : ideal;
        return Math.round(Math.max(edgePad, Math.min(ideal, maxLeft)));
    }

    anchors {
        top: !isBottom
        bottom: isBottom
        left: true
    }

    margins {
        top: !isBottom ? Math.max(0, BarMetrics.barHeight + BarMetrics.outerMargin + 6 - padTop) : 0
        bottom: isBottom ? Math.max(0, BarMetrics.barHeight + BarMetrics.outerMargin + 6 - padBottom) : 0
        left: Math.max(0, targetLeft - padX)
    }

    implicitWidth: cardWidth + padX * 2
    implicitHeight: card.implicitHeight + padTop + padBottom

    Rectangle {
        id: card
        x: win.padX
        y: win.padTop
        width: parent.width - win.padX * 2
        implicitHeight: body.implicitHeight + 32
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
                if (hovered) PopupState.hoverEnterPopup("weather");
                else PopupState.hoverLeavePopup("weather");
            }
        }

        Column {
            id: body
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 16
            spacing: 6

            // Location · HH:MM + Refresh button
            Item {
                width: parent.width
                height: 26

                Row {
                    anchors.left: parent.left
                    anchors.right: refreshBtn.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Text {
                        text: WeatherService.loaded
                            ? WeatherService.displayLocation
                            : (WeatherService.loading ? "Loading..." : (WeatherService.errorText || "Weather unavailable"))
                        color: Theme.surfaceText
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        visible: WeatherService.loaded && WeatherService.updatedAt.length > 0
                        text: `· ${WeatherService.updatedAt}`
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Rectangle {
                    id: refreshBtn
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 26
                    height: 26
                    radius: Theme.pillRadius
                    color: refreshMouse.containsMouse ? Theme.surfaceContainerHigh : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "󰑐"
                        color: WeatherService.loading ? Theme.primary : Theme.surfaceVariantText
                        font.family: Theme.fontMono
                        font.pixelSize: 15
                    }

                    MouseArea {
                        id: refreshMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: WeatherService.refresh()
                    }
                }
            }

            // Icon left of current temperature
            Row {
                spacing: 12
                topPadding: 2

                Text {
                    text: WeatherService.icon
                    color: WeatherService.loaded ? WeatherService.iconColor : Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 38
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: WeatherService.loaded
                        ? WeatherService.displayTemp
                        : (WeatherService.errorText || "—")
                    color: WeatherService.loaded ? WeatherService.tempColor : Theme.surfaceText
                    font.family: Theme.fontSans
                    font.pixelSize: 32
                    font.weight: Font.Bold
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            // Feels like
            Text {
                visible: WeatherService.loaded
                text: `Feels like ${WeatherService.displayFeelsLike}`
                color: Theme.surfaceVariantText
                font.family: Theme.fontSans
                font.pixelSize: 12
            }

            // High | Low | PoP (precip)
            Row {
                visible: WeatherService.loaded && WeatherService.hasTodayHighLow
                spacing: 6
                topPadding: 2

                Text {
                    text: `High ${WeatherService.displayHigh}`
                    color: WeatherService.highColor
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }

                Text {
                    text: "|"
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }

                Text {
                    text: `Low ${WeatherService.displayLow}`
                    color: WeatherService.lowColor
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }

                Text {
                    text: "|"
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }

                Text {
                    text: WeatherService.nowPopIcon
                    color: WeatherService.nowPopColor
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: `${WeatherService.nowPop}% (${WeatherService.precipAmt.toFixed(1)}${WeatherService.precipUnit})`
                    color: WeatherService.nowPopColor
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }
            }

            // Sunrise | Sunset | Moon Phase
            Row {
                visible: WeatherService.loaded && (WeatherService.sunrise.length > 0 || WeatherService.sunset.length > 0)
                spacing: 5
                topPadding: 1

                Text {
                    text: WeatherService.sunriseIcon
                    color: win.primaryAccent
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: `Sunrise ${WeatherService.sunrise || "—"}`
                    color: Theme.surfaceText
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: "|"
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: WeatherService.sunsetIcon
                    color: win.primaryAccent
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: `Sunset ${WeatherService.sunset || "—"}`
                    color: Theme.surfaceText
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    visible: WeatherService.moonLabel.length > 0
                    text: "|"
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    visible: WeatherService.moonLabel.length > 0
                    text: WeatherService.moonIcon
                    color: win.moonAccent
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    visible: WeatherService.moonLabel.length > 0
                    text: WeatherService.moonLabel
                    color: Theme.surfaceText
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            // Divider
            Item {
                visible: WeatherService.loaded && WeatherService.dailyForecast.length > 0
                width: parent.width
                height: 14

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 1
                    color: win.dividerColor
                }
            }

            // Daily Forecast Table (waybar-weather-widget box-drawing aesthetic, no hourly table)
            Rectangle {
                id: dailyBox
                visible: WeatherService.loaded && WeatherService.dailyForecast.length > 0
                width: parent.width
                implicitHeight: dailyCol.implicitHeight
                radius: Theme.radiusS
                color: Theme.withAlpha(Theme.surfaceContainerLow, 0.45)
                border.width: 1
                border.color: win.dividerColor
                clip: true

                Column {
                    id: dailyCol
                    width: parent.width

                    // Title header row
                    Item {
                        width: parent.width
                        height: 30

                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6

                            Text {
                                text: WeatherService.calendarIcon
                                color: win.primaryAccent
                                font.family: Theme.fontMono
                                font.pixelSize: 15
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                text: "Daily"
                                color: Theme.surfaceText
                                font.family: Theme.fontMono
                                font.pixelSize: 13
                                font.weight: Font.Bold
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: win.dividerColor
                    }

                    // Columns
                    Row {
                        id: dayRow
                        width: parent.width

                        Repeater {
                            model: WeatherService.dailyForecast

                            delegate: Item {
                                id: colItem
                                required property var modelData
                                required property int index

                                readonly property int count: Math.max(1, WeatherService.dailyForecast.length)
                                width: dayRow.width / count
                                implicitHeight: colContent.implicitHeight

                                // Left vertical cell separator (skip first)
                                Rectangle {
                                    visible: colItem.index > 0
                                    anchors.left: parent.left
                                    anchors.top: parent.top
                                    anchors.bottom: parent.bottom
                                    width: 1
                                    color: win.dividerColor
                                }

                                Column {
                                    id: colContent
                                    width: parent.width

                                    // Top section: Day / Icon / Date
                                    Column {
                                        width: parent.width
                                        topPadding: 8
                                        bottomPadding: 8
                                        spacing: 4

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: colItem.modelData.dayLabel
                                            color: colItem.modelData.isToday ? Theme.surfaceText : Theme.surfaceVariantText
                                            font.family: Theme.fontMono
                                            font.pixelSize: 11
                                            font.weight: colItem.modelData.isToday ? Font.Bold : Font.Normal
                                        }

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: WeatherService.weatherIconFor(colItem.modelData.code, true)
                                            color: Qt.color(WeatherService.weatherColorFor(colItem.modelData.code, true))
                                            font.family: Theme.fontMono
                                            font.pixelSize: 22
                                        }

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: colItem.modelData.dateLabel
                                            color: Theme.textMuted
                                            font.family: Theme.fontMono
                                            font.pixelSize: 10
                                        }
                                    }

                                    // Horizontal inner separator
                                    Rectangle {
                                        width: parent.width
                                        height: 1
                                        color: win.dividerColor
                                    }

                                    // Bottom section: High / Low / PoP
                                    Column {
                                        width: parent.width
                                        topPadding: 8
                                        bottomPadding: 8
                                        spacing: 3

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: `${Math.round(colItem.modelData.max)}${WeatherService.unitSuffix}`
                                            color: Qt.color(WeatherService.tempColorFor(colItem.modelData.max))
                                            font.family: Theme.fontMono
                                            font.pixelSize: 12
                                            font.weight: Font.Medium
                                        }

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: `${Math.round(colItem.modelData.min)}${WeatherService.unitSuffix}`
                                            color: Qt.color(WeatherService.tempColorFor(colItem.modelData.min))
                                            font.family: Theme.fontMono
                                            font.pixelSize: 12
                                        }

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: `${colItem.modelData.pop}%`
                                            color: Qt.color(WeatherService.popColorFor(colItem.modelData.pop))
                                            font.family: Theme.fontMono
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
}
