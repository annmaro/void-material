import QtQuick
import "../../Common"

// Shared bouncy popup motion inspired by dux-shell (M3 Expressive fastSpatial)
// and serpantinum (OutBack pop-in with snappy cubic close).
Item {
    id: root

    visible: false
    width: 0
    height: 0

    property bool open: false
    property bool isBottom: false

    property real progress: 0.0
    property real opacityValue: 0.0

    readonly property bool windowVisible: open || progress > 0.001 || opacityValue > 0.001

    readonly property real collapsedScale: {
        switch (SettingsData.animationEffect) {
        case "directional": return 0.96;
        case "depth": return 0.82;
        default: return 0.90;
        }
    }

    readonly property real travelOffset: {
        switch (SettingsData.animationEffect) {
        case "directional": return 48;
        case "depth": return 34;
        default: return 18;
        }
    }

    readonly property real scaleValue: collapsedScale + (1.0 - collapsedScale) * progress
    readonly property real translateY: (isBottom ? 1 : -1) * travelOffset * (1.0 - progress)

    ParallelAnimation {
        id: openAnim
        NumberAnimation {
            target: root
            property: "progress"
            to: 1.0
            duration: Anims.fastSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Anims.curves.fastSpatial
        }
        NumberAnimation {
            target: root
            property: "opacityValue"
            to: 1.0
            duration: Anims.fastEffectsMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Anims.curves.fastEffects
        }
    }

    ParallelAnimation {
        id: closeAnim
        NumberAnimation {
            target: root
            property: "progress"
            to: 0.0
            duration: Anims.effectsMs
            easing.type: Easing.InCubic
        }
        NumberAnimation {
            target: root
            property: "opacityValue"
            to: 0.0
            duration: Anims.fastEffectsMs
            easing.type: Easing.InCubic
        }
        onFinished: {
            if (!root.open) {
                root.progress = 0.0;
                root.opacityValue = 0.0;
            }
        }
    }

    function _sync() {
        openAnim.stop();
        closeAnim.stop();
        if (Anims.motionOff) {
            progress = open ? 1.0 : 0.0;
            opacityValue = open ? 1.0 : 0.0;
            return;
        }
        if (open) {
            if (progress < 0.001) {
                progress = 0.0;
                opacityValue = 0.0;
            }
            openAnim.restart();
        } else {
            if (progress > 0.001 || opacityValue > 0.001) {
                closeAnim.restart();
            } else {
                progress = 0.0;
                opacityValue = 0.0;
            }
        }
    }

    onOpenChanged: _sync()

    Component.onCompleted: {
        if (open) {
            if (Anims.motionOff) {
                progress = 1.0;
                opacityValue = 1.0;
            } else {
                Qt.callLater(_sync);
            }
        }
    }
}
