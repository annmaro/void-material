import QtQuick
import "../../Common"

SettingRow {
    id: root

    // Array of { value, label }
    property var options: []
    property var currentValue: null

    signal selected(var value)

    Rectangle {
        radius: Theme.pillRadius
        color: Theme.surfaceContainer
        border.width: 1
        border.color: Theme.borderSubtle
        implicitWidth: pillRow.implicitWidth + 6
        implicitHeight: 32

        Row {
            id: pillRow
            anchors.centerIn: parent
            spacing: 2

            Repeater {
                model: root.options

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool isSelected: modelData.value === root.currentValue

                    implicitWidth: optLabel.implicitWidth + 18
                    implicitHeight: 26
                    radius: Theme.pillRadius
                    color: isSelected
                        ? Theme.primaryContainer
                        : (optMouse.containsMouse ? Theme.surfaceContainerHigh : "transparent")

                    Behavior on color {
                        ColorAnimation { duration: Anims.fastEffectsMs }
                    }

                    Text {
                        id: optLabel
                        anchors.centerIn: parent
                        text: modelData.label
                        color: parent.isSelected ? Theme.primaryContainerText : Theme.surfaceVariantText
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: parent.isSelected ? Font.DemiBold : Font.Medium
                    }

                    MouseArea {
                        id: optMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selected(modelData.value)
                    }
                }
            }
        }
    }
}
