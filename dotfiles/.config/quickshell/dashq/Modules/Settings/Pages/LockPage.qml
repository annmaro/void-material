import QtQuick
import "../../../Common"
import ".."

Column {
    id: page
    spacing: 14

    readonly property var lockCfg: SettingsData.lock ?? ({})
    readonly property int lockMinutes: Math.max(1, Math.round((lockCfg.idleLockSeconds ?? 600) / 60))
    readonly property int screenOffMinutes: Math.max(1, Math.round((lockCfg.idleScreenOffSeconds ?? 900) / 60))

    Column {
        width: parent.width
        spacing: 2

        Text {
            text: "Lock & Idle"
            color: Theme.surfaceText
            font.family: Theme.fontSans
            font.pixelSize: 21
            font.weight: Font.Bold
        }

        Text {
            text: "Lock screen visuals, idle timeouts, and PAM service configuration."
            color: Theme.textMuted
            font.family: Theme.fontSans
            font.pixelSize: 13
        }
    }

    SettingSection {
        title: "Lock Screen Appearance"
        showReset: true
        resetLabel: "Reset lock"
        onResetClicked: SettingsData.resetSection("lock")

        ChoiceRow {
            showDivider: false
            label: "Background Mode"
            description: "Source used behind the lock screen overlay."
            options: [
                { value: "screenshot", label: "Screenshot" },
                { value: "image", label: "Image" },
                { value: "solid", label: "Solid" }
            ]
            currentValue: page.lockCfg.backgroundMode ?? "screenshot"
            modified: !SettingsData.isDefault("lock", "backgroundMode", page.lockCfg.backgroundMode ?? "screenshot")
            onSelected: (v) => SettingsData.setLock("backgroundMode", v)
            onResetClicked: SettingsData.resetLock("backgroundMode")
        }

        TextRow {
            visible: (page.lockCfg.backgroundMode ?? "screenshot") === "image"
            label: "Background Image Path"
            description: "Image displayed when Background Mode is set to Image."
            badgeText: "Apply"
            badgeTone: "accent"
            text: page.lockCfg.backgroundPath ?? ""
            placeholderText: "/path/to/lock-bg.png"
            mono: true
            modified: !SettingsData.isDefault("lock", "backgroundPath", page.lockCfg.backgroundPath ?? "")
            onApplied: (val) => SettingsData.setLock("backgroundPath", val.trim())
            onResetClicked: SettingsData.resetLock("backgroundPath")
        }

        SliderRow {
            label: "Blur Strength"
            description: "Blur intensity applied to the lock screen background."
            from: 0.0
            to: 1.0
            stepSize: 0.05
            value: page.lockCfg.blurStrength ?? 0.7
            valueText: `${Math.round((page.lockCfg.blurStrength ?? 0.7) * 100)}%`
            modified: !SettingsData.isDefault("lock", "blurStrength", page.lockCfg.blurStrength ?? 0.7)
            onValueEdited: (v) => SettingsData.setLock("blurStrength", v)
            onResetClicked: SettingsData.resetLock("blurStrength")
        }

        ToggleRow {
            label: "Show Seconds"
            description: "Display seconds on the lock screen clock."
            checked: !!(page.lockCfg.showSeconds ?? false)
            modified: !SettingsData.isDefault("lock", "showSeconds", !!(page.lockCfg.showSeconds ?? false))
            onToggled: (v) => SettingsData.setLock("showSeconds", v)
            onResetClicked: SettingsData.resetLock("showSeconds")
        }
    }

    SettingSection {
        title: "Idle Timers"

        SliderRow {
            showDivider: false
            label: "Lock After Idle"
            description: "Minutes of inactivity before locking the session."
            from: 1
            to: 30
            stepSize: 1
            value: page.lockMinutes
            valueText: `${page.lockMinutes} min`
            modified: !SettingsData.isDefault("lock", "idleLockSeconds", page.lockCfg.idleLockSeconds ?? 600)
            onValueEdited: (v) => SettingsData.setLock("idleLockSeconds", Math.round(v) * 60)
            onResetClicked: SettingsData.resetLock("idleLockSeconds")
        }

        SliderRow {
            label: "Screen Off After Idle"
            description: "Minutes of inactivity before putting displays to sleep."
            from: 1
            to: 60
            stepSize: 1
            value: page.screenOffMinutes
            valueText: `${page.screenOffMinutes} min`
            modified: !SettingsData.isDefault("lock", "idleScreenOffSeconds", page.lockCfg.idleScreenOffSeconds ?? 900)
            onValueEdited: (v) => SettingsData.setLock("idleScreenOffSeconds", Math.round(v) * 60)
            onResetClicked: SettingsData.resetLock("idleScreenOffSeconds")
        }
    }

    SettingSection {
        title: "Authentication"

        TextRow {
            showDivider: false
            label: "PAM Config"
            description: "Service name under /etc/pam.d used to verify your password."
            badgeText: "Next lock"
            badgeTone: "warning"
            text: page.lockCfg.pamConfig ?? "vlock"
            placeholderText: "vlock"
            mono: true
            modified: !SettingsData.isDefault("lock", "pamConfig", page.lockCfg.pamConfig ?? "vlock")
            onApplied: (val) => SettingsData.setLock("pamConfig", val.trim() || "vlock")
            onResetClicked: SettingsData.resetLock("pamConfig")
        }
    }
}
