pragma Singleton
import QtQuick
import Quickshell
import "../../Common"

Singleton {
    readonly property var density: SettingsData.density
    readonly property var barConfig: SettingsData.bar

    readonly property bool floating: barConfig?.floating ?? false
    readonly property string position: barConfig?.position ?? "top"
    readonly property int barHeight: density.barHeight
    readonly property int outerMargin: floating ? density.outerMargin : 0
    readonly property int pillPadding: density.pillPadding
    readonly property int pillSpacing: density.pillSpacing
    readonly property int innerSpacing: density.innerSpacing
    readonly property int widgetFontSize: density.widgetFontSize
    readonly property int iconSize: density.iconSize
    readonly property int pillRadius: floating ? (barConfig?.pillRadius ?? Theme.pillRadius) : 0
    readonly property real surfaceOpacity: barConfig?.opacity ?? 0.75
    readonly property real widgetOpacity: barConfig?.widgetOpacity ?? 0.75
    readonly property real popupOpacity: barConfig?.popupOpacity ?? 0.75
    readonly property int borderWidth: barConfig?.borderWidth ?? 0

    readonly property color pillFill: Theme.withAlpha(Theme.surfaceContainer, surfaceOpacity)
    readonly property color widgetFill: Theme.withAlpha(Theme.surfaceContainer, widgetOpacity)
    readonly property color popupFill: Theme.withAlpha(Theme.surfaceContainer, popupOpacity)
    readonly property color pillHoverFill: Theme.withAlpha(Theme.surfaceContainerHigh, Math.min(1.0, widgetOpacity + 0.08))
    readonly property color pillBorder: Theme.borderSubtle
    readonly property color bracketColor: Theme.primary
    readonly property color separatorColor: Theme.withAlpha(Theme.outline, 0.55)
}
