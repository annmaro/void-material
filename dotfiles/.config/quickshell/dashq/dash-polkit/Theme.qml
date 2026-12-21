pragma Singleton
import QtQuick
import "../Common" as Common

QtObject {
    // Forwarded from Common.Theme so dash-polkit automatically picks up matugen
    // colors while falling back to the warm void-material palette (#24211e / #c9b890).
    // Transparent backdrop so the polkit dialog floats without dimming the screen.
    readonly property color scrim: "transparent"
    readonly property color surface: Common.Theme.surface
    readonly property color surfaceElevated: Common.Theme.surfaceContainerHigh
    readonly property color surfaceHover: Common.Theme.surfaceContainerHighest
    readonly property color surfacePressed: Common.Theme.surfaceVariant
    readonly property color inputBackground: Common.Theme.background

    readonly property color borderSubtle: Common.Theme.borderSubtle
    readonly property color borderStrong: Common.Theme.borderStrong

    readonly property color textPrimary: Common.Theme.surfaceText
    readonly property color textSecondary: Common.Theme.surfaceVariantText
    readonly property color textMuted: Common.Theme.textMuted

    readonly property color accent: Common.Theme.primary
    readonly property color accentHover: Common.Theme.secondary
    readonly property color accentPressed: Common.Theme.tertiary
    readonly property color accentText: Common.Theme.primaryText

    readonly property color badgeBg: Common.Theme.withAlpha(Common.Theme.primary, 0.20)
    readonly property color badgeBorder: Common.Theme.withAlpha(Common.Theme.primary, 0.30)

    readonly property color error: Common.Theme.error
    readonly property color errorBg: Common.Theme.withAlpha(Common.Theme.error, 0.15)
    readonly property color errorBorder: Common.Theme.withAlpha(Common.Theme.error, 0.40)

    readonly property color infoBg: Common.Theme.withAlpha(Common.Theme.surfaceText, 0.12)

    // Typography
    readonly property string fontSans: Common.Theme.fontSans
    readonly property string fontMono: Common.Theme.fontMono

    // Radii & sizing
    readonly property int cardWidth: 520
    readonly property int cardRadius: 22
    readonly property int inputRadius: 12
    readonly property int buttonRadius: 12
    readonly property int pillRadius: 999
    readonly property int inputHeight: 54
    readonly property int buttonHeight: 48
    readonly property int cardPadding: 36
}
