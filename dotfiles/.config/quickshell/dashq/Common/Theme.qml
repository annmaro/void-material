pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."
import "StockThemes.js" as StockThemes

Singleton {
    id: root

    property var matugenColors: null
    property string _appliedColorsText: ""
    readonly property bool isLightMode: SessionData.isLightMode
    readonly property bool usingMatugen: SettingsData.matugenEnabled && matugenColors !== null

    readonly property var _fallback: StockThemes.getPalette(SettingsData.fallbackTheme, isLightMode)

    function _token(snakeKey, camelKey) {
        if (usingMatugen) {
            const mode = isLightMode ? "light" : "dark";
            const bucket = matugenColors?.colors?.[mode];
            if (bucket && bucket[snakeKey])
                return Qt.color(bucket[snakeKey]);
        }
        return Qt.color(_fallback[camelKey]);
    }

    function withAlpha(col, alpha) {
        return Qt.rgba(col.r, col.g, col.b, alpha);
    }

    // Material 3 semantic palette tokens
    readonly property color background: _token("background", "background")
    readonly property color backgroundText: _token("on_background", "onBackground")
    readonly property color surface: _token("surface", "surface")
    readonly property color surfaceDim: _token("surface_dim", "surfaceDim")
    readonly property color surfaceBright: _token("surface_bright", "surfaceBright")
    readonly property color surfaceContainerLowest: _token("surface_container_lowest", "surfaceContainerLowest")
    readonly property color surfaceContainerLow: _token("surface_container_low", "surfaceContainerLow")
    readonly property color surfaceContainer: _token("surface_container", "surfaceContainer")
    readonly property color surfaceContainerHigh: _token("surface_container_high", "surfaceContainerHigh")
    readonly property color surfaceContainerHighest: _token("surface_container_highest", "surfaceContainerHighest")
    readonly property color surfaceVariant: _token("surface_variant", "surfaceVariant")

    // Note: avoid `on<Capital>` property names — QML treats them as signal handlers.
    readonly property color surfaceText: _token("on_surface", "onSurface")
    readonly property color surfaceVariantText: _token("on_surface_variant", "onSurfaceVariant")
    readonly property color outline: _token("outline", "outline")
    readonly property color outlineVariant: _token("outline_variant", "outlineVariant")
    readonly property color inverseSurface: _token("inverse_surface", "inverseSurface")
    readonly property color inverseSurfaceText: _token("inverse_on_surface", "inverseOnSurface")
    readonly property color inversePrimary: _token("inverse_primary", "inversePrimary")

    readonly property color primary: _token("primary", "primary")
    readonly property color primaryText: _token("on_primary", "onPrimary")
    readonly property color primaryContainer: _token("primary_container", "primaryContainer")
    readonly property color primaryContainerText: _token("on_primary_container", "onPrimaryContainer")

    readonly property color secondary: _token("secondary", "secondary")
    readonly property color secondaryText: _token("on_secondary", "onSecondary")
    readonly property color secondaryContainer: _token("secondary_container", "secondaryContainer")
    readonly property color secondaryContainerText: _token("on_secondary_container", "onSecondaryContainer")

    readonly property color tertiary: _token("tertiary", "tertiary")
    readonly property color tertiaryText: _token("on_tertiary", "onTertiary")
    readonly property color tertiaryContainer: _token("tertiary_container", "tertiaryContainer")
    readonly property color tertiaryContainerText: _token("on_tertiary_container", "onTertiaryContainer")

    readonly property color error: _token("error", "error")
    readonly property color errorText: _token("on_error", "onError")
    readonly property color errorContainer: _token("error_container", "errorContainer")
    readonly property color errorContainerText: _token("on_error_container", "onErrorContainer")
    readonly property color shadow: _token("shadow", "shadow")

    // Convenient aliases for dash-polkit & bar surfaces
    readonly property color scrim: usingMatugen ? withAlpha(background, 0.55) : Qt.color(_fallback.scrim)
    readonly property color borderSubtle: usingMatugen ? withAlpha(outlineVariant, 0.35) : Qt.color("#1fffffff")
    readonly property color borderStrong: usingMatugen ? withAlpha(outline, 0.55) : Qt.color("#38ffffff")
    readonly property color textMuted: usingMatugen ? withAlpha(surfaceVariantText, 0.72) : Qt.color("#8d8579")

    // Typography
    readonly property string fontSans: SettingsData.fontSans
    readonly property string fontMono: SettingsData.fontMono

    // Radii & spacing tokens
    readonly property int radiusXS: 6
    readonly property int radiusS: 10
    readonly property int radiusM: 12
    readonly property int radiusL: 16
    readonly property int radiusXL: 22
    readonly property int pillRadius: 999

    function applyColorsJson(rawText) {
        if (!rawText || rawText.trim().length === 0)
            return;
        if (rawText === _appliedColorsText)
            return;
        try {
            const parsed = JSON.parse(rawText);
            if (parsed && parsed.colors && (parsed.colors.dark || parsed.colors.light)) {
                _appliedColorsText = rawText;
                matugenColors = parsed;
            }
        } catch (e) {
            console.warn("dashq Theme: failed to parse colors.json:", e);
        }
    }

    FileView {
        id: colorsFile
        path: Paths.colorsPath
        watchChanges: true
        printErrors: false
        onLoaded: root.applyColorsJson(text())
        onFileChanged: reload()
    }
}
