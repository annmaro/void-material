import QtQuick
import "../../../Common"
import "../../../Common/SettingsDefaults.js" as Defaults
import "../../../Services"
import ".."

Column {
    id: page
    spacing: 14

    Column {
        width: parent.width
        spacing: 2

        Text {
            text: "Appearance & Theme"
            color: Theme.surfaceText
            font.family: Theme.fontSans
            font.pixelSize: 21
            font.weight: Font.Bold
        }

        Text {
            text: "Live palette tokens, Matugen generation, motion speed, and typography."
            color: Theme.textMuted
            font.family: Theme.fontSans
            font.pixelSize: 13
        }
    }

    SettingSection {
        title: "Theme & Color Mode"
        showReset: true
        resetLabel: "Reset defaults"
        onResetClicked: SettingsData.resetSection("appearance")

        ChoiceRow {
            showDivider: false
            label: "Color Mode"
            description: "Applies to dashq surfaces and triggers Matugen regeneration when enabled."
            options: [
                { value: false, label: "Dark" },
                { value: true, label: "Light" }
            ]
            currentValue: SessionData.isLightMode
            onSelected: (v) => SessionData.setLightMode(v)
        }

        ToggleRow {
            label: "Dynamic Matugen Colors"
            description: MatugenService.available
                ? "Bind Material 3 tokens to colors.json generated from your wallpaper."
                : "matugen not found in PATH — using static fallback palette."
            checked: SettingsData.matugenEnabled
            modified: !SettingsData.isDefault("root", "matugenEnabled", SettingsData.matugenEnabled)
            onToggled: (v) => SettingsData.setRoot("matugenEnabled", v)
            onResetClicked: SettingsData.resetRoot("matugenEnabled")
        }

        Column {
            width: parent.width
            spacing: 8
            topPadding: 8
            bottomPadding: 8

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            Row {
                width: parent.width
                spacing: 8

                Column {
                    width: parent.width - schemeResetBtn.width - 8
                    spacing: 2

                    Text {
                        text: "Matugen Scheme"
                        color: Theme.surfaceText
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }

                    Text {
                        text: "Material 3 palette algorithm passed via matugen -t."
                        color: Theme.textMuted
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }
                }

                Rectangle {
                    id: schemeResetBtn
                    visible: !SettingsData.isDefault("root", "matugenScheme", SettingsData.matugenScheme)
                    implicitWidth: visible ? schemeResetLbl.implicitWidth + 16 : 0
                    implicitHeight: 24
                    radius: Theme.pillRadius
                    color: schemeResetMouse.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainer
                    border.width: 1
                    border.color: Theme.borderSubtle
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        id: schemeResetLbl
                        anchors.centerIn: parent
                        text: "Reset"
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                    }

                    MouseArea {
                        id: schemeResetMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: SettingsData.resetRoot("matugenScheme")
                    }
                }
            }

            Flow {
                width: parent.width
                spacing: 6

                Repeater {
                    model: Defaults.MATUGEN_SCHEMES

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool isSelected: modelData.value === SettingsData.matugenScheme

                        implicitWidth: schemeLbl.implicitWidth + 18
                        implicitHeight: 26
                        radius: Theme.pillRadius
                        color: isSelected
                            ? Theme.tertiaryContainer
                            : (schemeMouse.containsMouse ? Theme.surfaceContainerHigh : Theme.surfaceContainer)
                        border.width: 1
                        border.color: isSelected ? Theme.tertiary : Theme.borderSubtle

                        Behavior on color {
                            ColorAnimation { duration: Anims.fastEffectsMs }
                        }

                        Text {
                            id: schemeLbl
                            anchors.centerIn: parent
                            text: modelData.label
                            color: parent.isSelected ? Theme.tertiaryContainerText : Theme.surfaceVariantText
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            font.weight: parent.isSelected ? Font.DemiBold : Font.Medium
                        }

                        MouseArea {
                            id: schemeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: SettingsData.setRoot("matugenScheme", modelData.value)
                        }
                    }
                }
            }
        }

        ChoiceRow {
            label: "Fallback Theme"
            description: "Used when Matugen is disabled or colors.json is unavailable."
            options: [
                { value: "void-material", label: "void-material" }
            ]
            currentValue: SettingsData.fallbackTheme
            modified: !SettingsData.isDefault("root", "fallbackTheme", SettingsData.fallbackTheme)
            onSelected: (v) => SettingsData.setRoot("fallbackTheme", v)
            onResetClicked: SettingsData.resetRoot("fallbackTheme")
        }
    }

    SettingSection {
        title: "Wallpaper & Palette Action"
        description: "Explicit side effects that run matugen to update dashq and themed templates."

        TextRow {
            showDivider: false
            label: "Wallpaper Path"
            description: "Updates session.json and generates a new palette on Apply."
            badgeText: "Apply"
            badgeTone: "accent"
            text: SessionData.wallpaperPath
            placeholderText: "/path/to/wallpaper.png"
            mono: true
            onApplied: (val) => {
                const clean = val.trim();
                SessionData.setWallpaper(clean);
                if (clean.length > 0)
                    MatugenService.requestGenerate(clean, SessionData.isLightMode);
            }
        }

        SettingRow {
            label: "Regenerate Palette"
            description: MatugenService.running
                ? "Running matugen..."
                : (MatugenService.lastError.length > 0
                    ? `Last error: ${MatugenService.lastError}`
                    : (Theme.usingMatugen ? "Using generated Matugen palette." : "Using fallback palette."))
            badgeText: "Action"
            badgeTone: "accent"

            Rectangle {
                implicitWidth: regenLbl.implicitWidth + 24
                implicitHeight: 30
                radius: Theme.radiusS
                color: MatugenService.running
                    ? Theme.surfaceContainerHighest
                    : (regenMouse.containsMouse ? Theme.primary : Theme.primaryContainer)
                border.width: 1
                border.color: MatugenService.available ? Theme.primary : Theme.borderSubtle
                opacity: MatugenService.available && !MatugenService.running ? 1.0 : 0.6

                Text {
                    id: regenLbl
                    anchors.centerIn: parent
                    text: MatugenService.running ? "Generating…" : "Regenerate"
                    color: regenMouse.containsMouse && !MatugenService.running
                        ? Theme.primaryText
                        : Theme.primaryContainerText
                    font.family: Theme.fontSans
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: regenMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: MatugenService.available && !MatugenService.running && SessionData.wallpaperPath.length > 0
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: MatugenService.regenerate()
                }
            }
        }

        // Live M3 token preview swatches
        Column {
            width: parent.width
            topPadding: 8
            spacing: 6

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            Row {
                spacing: 8
                topPadding: 4

                Repeater {
                    model: [
                        { label: "Primary", col: Theme.primary },
                        { label: "Secondary", col: Theme.secondary },
                        { label: "Tertiary", col: Theme.tertiary },
                        { label: "Tertiary C.", col: Theme.tertiaryContainer },
                        { label: "Surface", col: Theme.surfaceContainer },
                        { label: "Elevated", col: Theme.surfaceContainerHigh },
                        { label: "Error", col: Theme.error }
                    ]

                    delegate: Column {
                        required property var modelData
                        spacing: 4

                        Rectangle {
                            width: 44
                            height: 22
                            radius: Theme.radiusXS
                            color: modelData.col
                            border.width: 1
                            border.color: Theme.borderSubtle
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.label
                            color: Theme.textMuted
                            font.family: Theme.fontSans
                            font.pixelSize: 9
                        }
                    }
                }
            }
        }
    }

    SettingSection {
        title: "Motion"

        ChoiceRow {
            showDivider: false
            label: "Animation Speed"
            description: "Global duration multiplier for M3 transitions across dashq."
            options: [
                { value: -1, label: "Off" },
                { value: 0, label: "0.5×" },
                { value: 1, label: "0.75×" },
                { value: 2, label: "1.0×" },
                { value: 3, label: "1.5×" },
                { value: 4, label: "2.0×" }
            ]
            currentValue: SettingsData.motionDuration
            modified: !SettingsData.isDefault("root", "motionDuration", SettingsData.motionDuration)
            onSelected: (v) => SettingsData.setRoot("motionDuration", v)
            onResetClicked: SettingsData.resetRoot("motionDuration")
        }

        ChoiceRow {
            label: "Animation Effect"
            description: "Spatial motion profile used by popups and transitions."
            options: [
                { value: "standard", label: "Standard" },
                { value: "directional", label: "Directional" },
                { value: "depth", label: "Depth" }
            ]
            currentValue: SettingsData.animationEffect
            modified: !SettingsData.isDefault("root", "animationEffect", SettingsData.animationEffect)
            onSelected: (v) => SettingsData.setRoot("animationEffect", v)
            onResetClicked: SettingsData.resetRoot("animationEffect")
        }
    }

    SettingSection {
        title: "Typography"

        TextRow {
            showDivider: false
            label: "Sans Font Family"
            description: "Comma-separated font stack for UI labels."
            text: SettingsData.fontSans
            applyOnEdit: true
            modified: !SettingsData.isDefault("root", "fontSans", SettingsData.fontSans)
            onApplied: (val) => SettingsData.setRoot("fontSans", val)
            onResetClicked: SettingsData.resetRoot("fontSans")
        }

        TextRow {
            label: "Mono Font Family"
            description: "Comma-separated font stack for icons and numeric readouts."
            text: SettingsData.fontMono
            applyOnEdit: true
            mono: true
            modified: !SettingsData.isDefault("root", "fontMono", SettingsData.fontMono)
            onApplied: (val) => SettingsData.setRoot("fontMono", val)
            onResetClicked: SettingsData.resetRoot("fontMono")
        }
    }
}
