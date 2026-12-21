pragma Singleton
import QtQuick
import Quickshell
import "."

// M3 Expressive motion tokens mirrored from dux-shell (Common/Theme.qml & AnimVariants.qml).
Singleton {
    id: root

    readonly property var durationScales: [0.5, 0.75, 1.0, 1.5, 2.0]
    readonly property bool motionOff: SettingsData.motionDuration < 0
    readonly property real scale: motionOff ? 0 : (durationScales[SettingsData.motionDuration] ?? 1.0)
    readonly property real springScale: motionOff ? 1.0 : scale

    function ms(specMs) {
        return Math.round(specMs * scale);
    }

    // Material 3 Expressive bezier control points (for Easing.BezierSpline)
    readonly property var curves: ({
        fastSpatial:    [0.42, 1.67, 0.21, 0.90, 1.0, 1.0],
        defaultSpatial: [0.38, 1.21, 0.22, 1.00, 1.0, 1.0],
        slowSpatial:    [0.39, 1.29, 0.35, 0.98, 1.0, 1.0],
        fastEffects:    [0.31, 0.94, 0.34, 1.00, 1.0, 1.0],
        effects:        [0.34, 0.80, 0.34, 1.00, 1.0, 1.0],
        slowEffects:    [0.34, 0.88, 0.34, 1.00, 1.0, 1.0]
    })

    readonly property int fastSpatialMs:    ms(350)
    readonly property int defaultSpatialMs: ms(500)
    readonly property int slowSpatialMs:    ms(650)
    readonly property int fastEffectsMs:    ms(150)
    readonly property int effectsMs:        ms(200)
    readonly property int slowEffectsMs:    ms(300)

    // Spring specifications (stiffness, damping)
    readonly property var springSpecs: ({
        fastSpatial:    [800, 2 * 0.6 * Math.sqrt(800)],
        defaultSpatial: [380, 2 * 0.8 * Math.sqrt(380)],
        slowSpatial:    [200, 2 * 0.8 * Math.sqrt(200)],
        fastEffects:    [3800, 2 * Math.sqrt(3800)],
        defaultEffects: [1600, 2 * Math.sqrt(1600)],
        slowEffects:    [800, 2 * Math.sqrt(800)]
    })

    // Motion variants matching dux-shell AnimVariants.qml
    readonly property real effectScaleCollapsed: {
        switch (SettingsData.animationEffect) {
        case "directional": return 1.0;
        case "depth": return 0.88;
        default: return 0.96;
        }
    }

    readonly property real effectAnimOffset: {
        switch (SettingsData.animationEffect) {
        case "directional": return 144;
        case "depth": return 56;
        default: return 16;
        }
    }
}
