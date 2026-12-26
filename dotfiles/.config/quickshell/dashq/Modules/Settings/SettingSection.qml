import QtQuick
import "../../Common"

Rectangle {
    id: root

    property string title: ""
    property string description: ""
    property bool showReset: false
    property string resetLabel: "Reset"
    default property alias content: bodyColumn.data

    signal resetClicked()

    width: parent ? parent.width : 0
    implicitHeight: outerColumn.implicitHeight + 28
    radius: Theme.radiusL
    color: Theme.surfaceContainerLow
    border.width: 1
    border.color: Theme.borderSubtle

    Column {
        id: outerColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 14
        spacing: 10

        Item {
            width: parent.width
            implicitHeight: Math.max(headerCol.implicitHeight, resetBtn.visible ? resetBtn.implicitHeight : 0)
            visible: root.title.length > 0 || root.showReset

            Column {
                id: headerCol
                anchors.left: parent.left
                anchors.right: resetBtn.visible ? resetBtn.left : parent.right
                anchors.rightMargin: resetBtn.visible ? 12 : 0
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                Text {
                    text: root.title
                    color: Theme.surfaceText
                    font.family: Theme.fontSans
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    visible: root.title.length > 0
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
                id: resetBtn
                visible: root.showReset
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: resetRow.implicitWidth + 16
                implicitHeight: 28
                radius: Theme.pillRadius
                color: resetMouse.containsMouse ? Theme.surfaceContainerHigh : Theme.surfaceContainer
                border.width: 1
                border.color: Theme.borderSubtle

                Row {
                    id: resetRow
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰑐"
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.resetLabel
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }

                MouseArea {
                    id: resetMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.resetClicked()
                }
            }
        }

        Column {
            id: bodyColumn
            width: parent.width
            spacing: 0
        }
    }
}
