import QtQuick
import "../../Common"

SettingRow {
    id: root

    property real value: 0
    property real from: 0
    property real to: 100
    property real stepSize: 1
    property string valueText: String(Math.round(value))
    property int trackWidth: 160

    signal valueEdited(real value)

    function _quantize(raw) {
        const clamped = Math.max(root.from, Math.min(root.to, raw));
        if (root.stepSize <= 0)
            return clamped;
        const steps = Math.round((clamped - root.from) / root.stepSize);
        const result = root.from + steps * root.stepSize;
        return Math.max(root.from, Math.min(root.to, Number(result.toFixed(4))));
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        width: 54
        horizontalAlignment: Text.AlignRight
        text: root.valueText
        color: Theme.surfaceVariantText
        font.family: Theme.fontMono
        font.pixelSize: 12
        font.weight: Font.Medium
    }

    Item {
        id: trackItem
        width: root.trackWidth
        height: 22
        anchors.verticalCenter: parent.verticalCenter

        readonly property real ratio: root.to > root.from
            ? Math.max(0, Math.min(1, (root.value - root.from) / (root.to - root.from)))
            : 0

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 6
            radius: Theme.pillRadius
            color: Theme.surfaceContainerHighest

            Rectangle {
                height: parent.height
                width: Math.max(6, parent.width * trackItem.ratio)
                radius: Theme.pillRadius
                color: Theme.primary
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: Math.max(0, Math.min(parent.width - width, parent.width * trackItem.ratio - width / 2))
            width: 14
            height: 14
            radius: Theme.pillRadius
            color: Theme.primary
            border.width: 2
            border.color: Theme.surfaceContainerLow
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: (e) => {
                const raw = root.from + (e.x / width) * (root.to - root.from);
                root.valueEdited(root._quantize(raw));
            }
            onPositionChanged: (e) => {
                if (pressed) {
                    const raw = root.from + (e.x / width) * (root.to - root.from);
                    root.valueEdited(root._quantize(raw));
                }
            }
            onWheel: (w) => {
                const delta = w.angleDelta.y > 0 ? root.stepSize : -root.stepSize;
                root.valueEdited(root._quantize(root.value + delta));
            }
        }
    }
}
