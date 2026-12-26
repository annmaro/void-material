import QtQuick
import "../../Common"

Item {
    id: root

    property string label: ""
    property string description: ""
    property string badgeText: ""
    property string badgeTone: "warning"
    property bool modified: false
    property bool showDivider: true
    property bool stackControl: false
    default property alias controlData: controlSlot.data

    signal resetClicked()

    width: parent ? parent.width : 0
    implicitHeight: mainColumn.implicitHeight

    Column {
        id: mainColumn
        width: parent.width
        spacing: 0

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.borderSubtle
            visible: root.showDivider
        }

        Column {
            width: parent.width
            topPadding: 10
            bottomPadding: 10
            spacing: root.stackControl ? 8 : 0

            Item {
                width: parent.width
                implicitHeight: Math.max(labelBlock.implicitHeight, rightRow.implicitHeight, 28)
                visible: !root.stackControl

                Column {
                    id: labelBlock
                    anchors.left: parent.left
                    anchors.right: rightRow.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Row {
                        spacing: 6

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.label
                            color: Theme.surfaceText
                            font.family: Theme.fontSans
                            font.pixelSize: 14
                            font.weight: Font.Medium
                        }

                        Badge {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: root.badgeText.length > 0
                            text: root.badgeText
                            tone: root.badgeTone
                        }
                    }

                    Text {
                        width: parent.width
                        text: root.description
                        color: Theme.textMuted
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                        visible: root.description.length > 0
                    }
                }

                Row {
                    id: rightRow
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Row {
                        id: controlSlot
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                    }

                    Rectangle {
                        visible: root.modified
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24
                        height: 24
                        radius: Theme.pillRadius
                        color: resetArea.containsMouse ? Theme.surfaceContainerHigh : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "󰑐"
                            color: resetArea.containsMouse ? Theme.primary : Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                        }

                        MouseArea {
                            id: resetArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.resetClicked()
                        }
                    }
                }
            }

            // Stacked variant (for wide text fields / sliders)
            Item {
                width: parent.width
                implicitHeight: Math.max(stackedLabelBlock.implicitHeight, stackedResetBtn.visible ? 24 : 0)
                visible: root.stackControl

                Column {
                    id: stackedLabelBlock
                    anchors.left: parent.left
                    anchors.right: stackedResetBtn.visible ? stackedResetBtn.left : parent.right
                    anchors.rightMargin: stackedResetBtn.visible ? 8 : 0
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Row {
                        spacing: 6

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.label
                            color: Theme.surfaceText
                            font.family: Theme.fontSans
                            font.pixelSize: 14
                            font.weight: Font.Medium
                        }

                        Badge {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: root.badgeText.length > 0
                            text: root.badgeText
                            tone: root.badgeTone
                        }
                    }

                    Text {
                        width: parent.width
                        text: root.description
                        color: Theme.textMuted
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                        visible: root.description.length > 0
                    }
                }

                Rectangle {
                    id: stackedResetBtn
                    visible: root.modified
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 24
                    radius: Theme.pillRadius
                    color: stackedResetArea.containsMouse ? Theme.surfaceContainerHigh : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "󰑐"
                        color: stackedResetArea.containsMouse ? Theme.primary : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                    }

                    MouseArea {
                        id: stackedResetArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.resetClicked()
                    }
                }
            }

            Loader {
                active: root.stackControl
                visible: root.stackControl
                width: parent.width
                sourceComponent: Item {
                    width: parent ? parent.width : 0
                    implicitHeight: stackedControlContent.childrenRect.height
                    Item {
                        id: stackedControlContent
                        width: parent.width
                    }
                }
            }
        }
    }
}
