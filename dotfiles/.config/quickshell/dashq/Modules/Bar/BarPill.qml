import QtQuick
import "../../Common"

Rectangle {
    id: pill

    property bool hovered: false
    property bool interactive: false
    property bool active: false
    property bool shown: true
    default property alias content: innerRow.data
    property alias overlay: overlayLayer.data

    visible: shown
    height: BarMetrics.barHeight
    implicitHeight: BarMetrics.barHeight
    implicitWidth: innerRow.implicitWidth + (BarMetrics.floating ? BarMetrics.pillPadding : 6) * 2
    radius: BarMetrics.pillRadius
    color: {
        if (pill.active || (pill.interactive && pill.hovered))
            return BarMetrics.pillHoverFill;
        if (!BarMetrics.floating)
            return "transparent";
        return BarMetrics.widgetFill;
    }
    border.width: BarMetrics.floating ? BarMetrics.borderWidth : 0
    border.color: pill.active ? Theme.withAlpha(Theme.primary, 0.65) : BarMetrics.pillBorder

    Behavior on color {
        ColorAnimation { duration: Anims.fastEffectsMs }
    }
    Behavior on border.color {
        ColorAnimation { duration: Anims.fastEffectsMs }
    }
    Behavior on implicitWidth {
        NumberAnimation {
            duration: Anims.fastSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Anims.curves.fastSpatial
        }
    }

    Row {
        id: innerRow
        anchors.centerIn: parent
        height: parent.height
        spacing: BarMetrics.innerSpacing
    }

    Item {
        id: overlayLayer
        anchors.fill: parent
    }
}
