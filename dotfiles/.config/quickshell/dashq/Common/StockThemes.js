.pragma library

// Static fallback palette matching dash-polkit's original warm void-material tokens.
var VOID_MATERIAL_DARK = {
    background: "#1a1816",
    surface: "#24211e",
    surfaceContainerLow: "#1e1b18",
    surfaceContainer: "#24211e",
    surfaceContainerHigh: "#302c28",
    surfaceContainerHighest: "#3a3530",
    surfaceVariant: "#453f39",
    onSurface: "#f5efe6",
    onSurfaceVariant: "#c4bcb0",
    outline: "#8d8579",
    outlineVariant: "#38ffffff",
    primary: "#c9b890",
    onPrimary: "#1c1914",
    primaryContainer: "#33c9b890",
    onPrimaryContainer: "#f5efe6",
    secondary: "#d6c7a3",
    onSecondary: "#1c1914",
    secondaryContainer: "#3a3530",
    onSecondaryContainer: "#f5efe6",
    tertiary: "#b8a67d",
    onTertiary: "#1c1914",
    error: "#e06c5b",
    onError: "#1c1914",
    errorContainer: "#26e06c5b",
    onErrorContainer: "#f5efe6",
    scrim: "#8c0b0907"
};

var VOID_MATERIAL_LIGHT = {
    background: "#f6f2eb",
    surface: "#f6f2eb",
    surfaceContainerLow: "#f0ebe2",
    surfaceContainer: "#e9e3d8",
    surfaceContainerHigh: "#e1dad0",
    surfaceContainerHighest: "#d7cfc2",
    surfaceVariant: "#cec6b8",
    onSurface: "#24211e",
    onSurfaceVariant: "#595249",
    outline: "#7b7367",
    outlineVariant: "#3324211e",
    primary: "#7a6636",
    onPrimary: "#ffffff",
    primaryContainer: "#e6d8b3",
    onPrimaryContainer: "#241d0a",
    secondary: "#6c6148",
    onSecondary: "#ffffff",
    secondaryContainer: "#e3d8c1",
    onSecondaryContainer: "#241f14",
    tertiary: "#5c6b53",
    onTertiary: "#ffffff",
    error: "#b33a2c",
    onError: "#ffffff",
    errorContainer: "#f5d7d3",
    onErrorContainer: "#3d0f0a",
    scrim: "#660b0907"
};

function getPalette(name, isLight) {
    return isLight ? VOID_MATERIAL_LIGHT : VOID_MATERIAL_DARK;
}
