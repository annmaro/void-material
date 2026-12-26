import QtQuick
import "../../../Common"
import "../../../Services"
import ".."

Column {
    id: page
    spacing: 14

    readonly property var weatherCfg: SettingsData.weather ?? ({})

    Column {
        width: parent.width
        spacing: 2

        Text {
            text: "Weather"
            color: Theme.surfaceText
            font.family: Theme.fontSans
            font.pixelSize: 21
            font.weight: Font.Bold
        }

        Text {
            text: "Configure units, location privacy, and refresh cadence for WeatherService."
            color: Theme.textMuted
            font.family: Theme.fontSans
            font.pixelSize: 13
        }
    }

    SettingSection {
        title: "Display & Polling"
        showReset: true
        resetLabel: "Reset weather"
        onResetClicked: SettingsData.resetSection("weather")

        ChoiceRow {
            showDivider: false
            label: "Temperature Unit"
            description: "Switches temperature and precipitation units immediately."
            options: [
                { value: "C", label: "Celsius (°C)" },
                { value: "F", label: "Fahrenheit (°F)" }
            ]
            currentValue: page.weatherCfg.unit ?? "C"
            modified: !SettingsData.isDefault("weather", "unit", page.weatherCfg.unit ?? "C")
            onSelected: (v) => SettingsData.setWeather("unit", v)
            onResetClicked: SettingsData.resetWeather("unit")
        }

        ToggleRow {
            label: "Show City Name"
            description: "Display city and region in the weather popup instead of country/timezone only."
            checked: !!(page.weatherCfg.showCity ?? false)
            modified: !SettingsData.isDefault("weather", "showCity", !!(page.weatherCfg.showCity ?? false))
            onToggled: (v) => SettingsData.setWeather("showCity", v)
            onResetClicked: SettingsData.resetWeather("showCity")
        }

        SliderRow {
            label: "Refresh Interval"
            description: "How often dashq fetches forecast updates from Open-Meteo."
            from: 5
            to: 120
            stepSize: 5
            value: page.weatherCfg.refreshMinutes ?? 20
            valueText: `${page.weatherCfg.refreshMinutes ?? 20} min`
            modified: !SettingsData.isDefault("weather", "refreshMinutes", page.weatherCfg.refreshMinutes ?? 20)
            onValueEdited: (v) => SettingsData.setWeather("refreshMinutes", Math.round(v))
            onResetClicked: SettingsData.resetWeather("refreshMinutes")
        }

        SettingRow {
            label: "Refresh Now"
            description: WeatherService.loading
                ? "Fetching latest forecast..."
                : (WeatherService.errorText.length > 0
                    ? `Status: ${WeatherService.errorText}`
                    : (WeatherService.updatedAt.length > 0
                        ? `Last updated at ${WeatherService.updatedAt}`
                        : "Not fetched yet."))
            badgeText: "Action"
            badgeTone: "accent"

            Rectangle {
                implicitWidth: refreshLbl.implicitWidth + 24
                implicitHeight: 30
                radius: Theme.radiusS
                color: WeatherService.loading
                    ? Theme.surfaceContainerHighest
                    : (refreshMouse.containsMouse ? Theme.primary : Theme.primaryContainer)
                border.width: 1
                border.color: Theme.primary

                Text {
                    id: refreshLbl
                    anchors.centerIn: parent
                    text: WeatherService.loading ? "Refreshing…" : "Refresh"
                    color: refreshMouse.containsMouse && !WeatherService.loading
                        ? Theme.primaryText
                        : Theme.primaryContainerText
                    font.family: Theme.fontSans
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: refreshMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: !WeatherService.loading
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: WeatherService.refresh()
                }
            }
        }
    }
}
