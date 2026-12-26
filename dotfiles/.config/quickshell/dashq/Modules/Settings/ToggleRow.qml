import QtQuick
import "../../Common"

SettingRow {
    id: root

    property bool checked: false
    signal toggled(bool value)

    Rectangle {
        width: 44
        height: 24
        radius: Theme.pillRadius
        color: root.checked ? Theme.primary : Theme.surfaceContainerHighest
        border.width: 1
        border.color: root.checked ? Theme.primary : Theme.borderStrong

        Behavior on color {
            ColorAnimation { duration: Anims.fastEffectsMs }
        }

        Rectangle {
            width: 18
            height: 18
            radius: Theme.pillRadius
            anchors.verticalCenter: parent.verticalCenter
            x: root.checked ? parent.width - width - 3 : 3
            color: root.checked ? Theme.primaryText : Theme.surfaceVariantText

            Behavior on x {
                NumberAnimation {
                    duration: Anims.fastSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Anims.curves.fastSpatial
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggled(!root.checked)
        }
    }
}
