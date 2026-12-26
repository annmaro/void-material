import QtQuick
import QtQuick.Controls
import "../../Common"

Item {
    id: root

    property string label: ""
    property string description: ""
    property string badgeText: ""
    property string badgeTone: "warning"
    property bool modified: false
    property bool showDivider: true
    property string text: ""
    property string placeholderText: ""
    property bool applyOnEdit: false
    property bool mono: false
    property string previewText: ""

    signal applied(string value)
    signal resetClicked()

    property string _draft: text
    readonly property bool isDirty: _draft !== text

    onTextChanged: {
        if (!field.activeFocus)
            _draft = text;
    }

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
            spacing: 7

            Item {
                width: parent.width
                implicitHeight: Math.max(labelCol.implicitHeight, resetBtn.visible ? 24 : 0)

                Column {
                    id: labelCol
                    anchors.left: parent.left
                    anchors.right: resetBtn.visible ? resetBtn.left : parent.right
                    anchors.rightMargin: resetBtn.visible ? 8 : 0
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
                    id: resetBtn
                    visible: root.modified
                    anchors.right: parent.right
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
                        onClicked: {
                            root.resetClicked();
                            root._draft = root.text;
                        }
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 8

                TextField {
                    id: field
                    width: applyBtn.visible ? parent.width - applyBtn.width - 8 : parent.width
                    height: 38
                    text: root._draft
                    placeholderText: root.placeholderText
                    color: Theme.surfaceText
                    placeholderTextColor: Theme.textMuted
                    selectionColor: Theme.primaryContainer
                    selectedTextColor: Theme.primaryContainerText
                    font.family: root.mono ? Theme.fontMono : Theme.fontSans
                    font.pixelSize: 13
                    leftPadding: 10
                    rightPadding: 10

                    background: Rectangle {
                        radius: Theme.radiusS
                        color: Theme.surfaceContainer
                        border.width: 1
                        border.color: field.activeFocus ? Theme.primary : Theme.borderSubtle
                    }

                    onTextEdited: {
                        root._draft = text;
                        if (root.applyOnEdit)
                            root.applied(text);
                    }

                    onAccepted: {
                        root._draft = text;
                        root.applied(text);
                    }
                }

                Rectangle {
                    id: applyBtn
                    visible: !root.applyOnEdit
                    width: 72
                    height: 38
                    radius: Theme.radiusS
                    color: root.isDirty
                        ? (applyMouse.containsMouse ? Theme.primary : Theme.primaryContainer)
                        : Theme.surfaceContainer
                    border.width: 1
                    border.color: root.isDirty ? Theme.primary : Theme.borderSubtle

                    Text {
                        anchors.centerIn: parent
                        text: "Apply"
                        color: root.isDirty
                            ? (applyMouse.containsMouse ? Theme.primaryText : Theme.primaryContainerText)
                            : Theme.textMuted
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: applyMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.applied(root._draft)
                    }
                }
            }

            Text {
                visible: root.previewText.length > 0
                text: root.previewText
                color: Theme.primary
                font.family: root.mono ? Theme.fontMono : Theme.fontSans
                font.pixelSize: 12
            }
        }
    }
}
