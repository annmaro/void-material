import QtQuick
import "../../../Common"
import "../../../Common/SettingsDefaults.js" as Defaults
import ".."

Column {
    id: page
    spacing: 14

    readonly property var barCfg: SettingsData.bar ?? ({})
    readonly property var clockNow: new Date()

    function _sectionKey(section) {
        if (section === "left") return "leftWidgets";
        if (section === "center") return "centerWidgets";
        return "rightWidgets";
    }

    function _widgetsIn(section) {
        const key = _sectionKey(section);
        const arr = barCfg[key];
        return Array.isArray(arr) ? arr : [];
    }

    function _widgetLabel(id) {
        for (let i = 0; i < Defaults.ALL_BAR_WIDGETS.length; i++) {
            if (Defaults.ALL_BAR_WIDGETS[i].id === id)
                return Defaults.ALL_BAR_WIDGETS[i].label;
        }
        return id;
    }

    function _removeFromAll(widgetId) {
        const keys = ["leftWidgets", "centerWidgets", "rightWidgets"];
        for (let k = 0; k < keys.length; k++) {
            const list = (barCfg[keys[k]] || []).filter(item => item !== widgetId);
            if (list.length !== (barCfg[keys[k]] || []).length)
                SettingsData.setBar(keys[k], list);
        }
    }

    function _toggleWidgetInSection(widgetId, section) {
        const key = _sectionKey(section);
        const list = _widgetsIn(section).slice();
        const idx = list.indexOf(widgetId);
        if (idx >= 0) {
            list.splice(idx, 1);
            SettingsData.setBar(key, list);
        } else {
            _removeFromAll(widgetId);
            const target = _widgetsIn(section).slice();
            target.push(widgetId);
            SettingsData.setBar(key, target);
        }
    }

    function _moveWidget(section, index, delta) {
        const key = _sectionKey(section);
        const list = _widgetsIn(section).slice();
        const nextIdx = index + delta;
        if (nextIdx < 0 || nextIdx >= list.length)
            return;
        const tmp = list[index];
        list[index] = list[nextIdx];
        list[nextIdx] = tmp;
        SettingsData.setBar(key, list);
    }

    function _widgetSection(widgetId) {
        if (_widgetsIn("left").indexOf(widgetId) >= 0) return "left";
        if (_widgetsIn("center").indexOf(widgetId) >= 0) return "center";
        if (_widgetsIn("right").indexOf(widgetId) >= 0) return "right";
        return "";
    }

    Column {
        width: parent.width
        spacing: 2

        Text {
            text: "Bar"
            color: Theme.surfaceText
            font.family: Theme.fontSans
            font.pixelSize: 21
            font.weight: Font.Bold
        }

        Text {
            text: "Live pill bar layout, density, opacity, clock format, and widget order."
            color: Theme.textMuted
            font.family: Theme.fontSans
            font.pixelSize: 13
        }
    }

    SettingSection {
        title: "General"
        showReset: true
        resetLabel: "Reset bar"
        onResetClicked: SettingsData.resetSection("bar")

        ToggleRow {
            showDivider: false
            label: "Show Bar"
            description: "Toggle visibility of the dashq bar across all monitors."
            checked: SessionData.barVisible
            onToggled: (v) => {
                if (v !== SessionData.barVisible)
                    SessionData.toggleBarVisible();
            }
        }

        ChoiceRow {
            label: "Position"
            description: "Anchor the bar to the top or bottom screen edge."
            options: [
                { value: "top", label: "Top" },
                { value: "bottom", label: "Bottom" }
            ]
            currentValue: page.barCfg.position ?? "top"
            modified: !SettingsData.isDefault("bar", "position", page.barCfg.position ?? "top")
            onSelected: (v) => SettingsData.setBar("position", v)
            onResetClicked: SettingsData.resetBar("position")
        }

        ToggleRow {
            label: "Floating Pills"
            description: "Render separated floating pills with click-through gaps."
            checked: !!(page.barCfg.floating ?? false)
            modified: !SettingsData.isDefault("bar", "floating", !!(page.barCfg.floating ?? false))
            onToggled: (v) => SettingsData.setFloating(v)
            onResetClicked: SettingsData.resetBar("floating")
        }
    }

    SettingSection {
        title: "Metrics & Surface"

        ChoiceRow {
            showDivider: false
            label: "Density"
            description: "Controls bar height, padding, font size, and icon size."
            options: [
                { value: "spacious", label: "Spacious" },
                { value: "comfortable", label: "Comfortable" },
                { value: "compact", label: "Compact" },
                { value: "dense", label: "Dense" }
            ]
            currentValue: page.barCfg.density ?? "comfortable"
            modified: !SettingsData.isDefault("bar", "density", page.barCfg.density ?? "comfortable")
            onSelected: (v) => SettingsData.setDensity(v)
            onResetClicked: SettingsData.resetBar("density")
        }

        SliderRow {
            label: "Bar Background Opacity"
            description: "Background alpha for the docked full-width bar surface."
            from: 0.25
            to: 1.0
            stepSize: 0.01
            value: page.barCfg.opacity ?? 0.75
            valueText: `${Math.round((page.barCfg.opacity ?? 0.75) * 100)}%`
            modified: !SettingsData.isDefault("bar", "opacity", page.barCfg.opacity ?? 0.75)
            onValueEdited: (v) => SettingsData.setBar("opacity", v)
            onResetClicked: SettingsData.resetBar("opacity")
        }

        SliderRow {
            label: "Widget Background Opacity"
            description: "Background alpha for individual bar widgets."
            from: 0.0
            to: 1.0
            stepSize: 0.01
            value: page.barCfg.widgetOpacity ?? 0.75
            valueText: `${Math.round((page.barCfg.widgetOpacity ?? 0.75) * 100)}%`
            modified: !SettingsData.isDefault("bar", "widgetOpacity", page.barCfg.widgetOpacity ?? 0.75)
            onValueEdited: (v) => SettingsData.setBar("widgetOpacity", v)
            onResetClicked: SettingsData.resetBar("widgetOpacity")
        }

        SliderRow {
            label: "Popup Opacity"
            description: "Background alpha for calendar, controls, weather, media, and notification popups."
            from: 0.25
            to: 1.0
            stepSize: 0.01
            value: page.barCfg.popupOpacity ?? 0.75
            valueText: `${Math.round((page.barCfg.popupOpacity ?? 0.75) * 100)}%`
            modified: !SettingsData.isDefault("bar", "popupOpacity", page.barCfg.popupOpacity ?? 0.75)
            onValueEdited: (v) => SettingsData.setBar("popupOpacity", v)
            onResetClicked: SettingsData.resetBar("popupOpacity")
        }

        SliderRow {
            label: "Border Width"
            description: "Outline width around bar pills in pixels."
            from: 0
            to: 4
            stepSize: 1
            value: page.barCfg.borderWidth ?? 0
            valueText: `${page.barCfg.borderWidth ?? 0} px`
            modified: !SettingsData.isDefault("bar", "borderWidth", page.barCfg.borderWidth ?? 0)
            onValueEdited: (v) => SettingsData.setBar("borderWidth", Math.round(v))
            onResetClicked: SettingsData.resetBar("borderWidth")
        }

        SliderRow {
            label: "Pill Radius"
            description: "Corner radius when floating (set max for full pill)."
            from: 0
            to: 24
            stepSize: 1
            value: Math.min(24, page.barCfg.pillRadius ?? 0)
            valueText: (page.barCfg.pillRadius ?? 0) >= 24 ? "Pill" : `${page.barCfg.pillRadius ?? 0} px`
            modified: !SettingsData.isDefault("bar", "pillRadius", page.barCfg.pillRadius ?? 0)
            onValueEdited: (v) => SettingsData.setBar("pillRadius", Math.round(v) >= 24 ? 999 : Math.round(v))
            onResetClicked: SettingsData.resetBar("pillRadius")
        }
    }

    SettingSection {
        title: "Clock"

        TextRow {
            showDivider: false
            label: "Format String"
            description: "Qt date/time pattern. Adding 's' enables per-second updates."
            text: page.barCfg.clockFormat ?? "HH:mm ddd d MMM"
            applyOnEdit: true
            mono: true
            previewText: `Preview: ${Qt.formatDateTime(new Date(), (page.barCfg.clockFormat ?? "HH:mm ddd d MMM") || "HH:mm ddd d MMM")}`
            modified: !SettingsData.isDefault("bar", "clockFormat", page.barCfg.clockFormat ?? "HH:mm ddd d MMM")
            onApplied: (val) => SettingsData.setBar("clockFormat", val)
            onResetClicked: SettingsData.resetBar("clockFormat")
        }
    }

    SettingSection {
        title: "Widgets & Order"
        description: "Reorder active widgets within each section or toggle them between Left, Center, and Right."

        Column {
            width: parent.width
            spacing: 10

            Repeater {
                model: [
                    { key: "left", title: "Left Section" },
                    { key: "center", title: "Center Section" },
                    { key: "right", title: "Right Section" }
                ]

                delegate: Column {
                    id: secBlock
                    required property var modelData
                    readonly property var items: page._widgetsIn(modelData.key)
                    width: parent.width
                    spacing: 4

                    Text {
                        text: secBlock.modelData.title
                        color: Theme.primary
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        topPadding: 4
                    }

                    Text {
                        visible: secBlock.items.length === 0
                        text: "No widgets in this section."
                        color: Theme.textMuted
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                    }

                    Repeater {
                        model: secBlock.items

                        delegate: Rectangle {
                            required property var modelData
                            required property int index

                            width: secBlock.width
                            height: 36
                            radius: Theme.radiusS
                            color: Theme.surfaceContainer
                            border.width: 1
                            border.color: Theme.borderSubtle

                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                text: page._widgetLabel(modelData)
                                color: Theme.surfaceText
                                font.family: Theme.fontSans
                                font.pixelSize: 13
                                font.weight: Font.Medium
                            }

                            Row {
                                anchors.right: parent.right
                                anchors.rightMargin: 6
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4

                                // Move up
                                Rectangle {
                                    width: 24
                                    height: 22
                                    radius: Theme.radiusXS
                                    color: upMouse.containsMouse && index > 0 ? Theme.surfaceContainerHigh : "transparent"
                                    opacity: index > 0 ? 1.0 : 0.35

                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰁝"
                                        color: Theme.surfaceVariantText
                                        font.family: Theme.fontMono
                                        font.pixelSize: 12
                                    }

                                    MouseArea {
                                        id: upMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: index > 0
                                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        onClicked: page._moveWidget(secBlock.modelData.key, index, -1)
                                    }
                                }

                                // Move down
                                Rectangle {
                                    width: 24
                                    height: 22
                                    radius: Theme.radiusXS
                                    color: downMouse.containsMouse && index < secBlock.items.length - 1 ? Theme.surfaceContainerHigh : "transparent"
                                    opacity: index < secBlock.items.length - 1 ? 1.0 : 0.35

                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰁅"
                                        color: Theme.surfaceVariantText
                                        font.family: Theme.fontMono
                                        font.pixelSize: 12
                                    }

                                    MouseArea {
                                        id: downMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: index < secBlock.items.length - 1
                                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        onClicked: page._moveWidget(secBlock.modelData.key, index, 1)
                                    }
                                }

                                // Remove
                                Rectangle {
                                    width: 24
                                    height: 22
                                    radius: Theme.radiusXS
                                    color: rmMouse.containsMouse ? Theme.errorContainer : "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰅖"
                                        color: rmMouse.containsMouse ? Theme.error : Theme.textMuted
                                        font.family: Theme.fontMono
                                        font.pixelSize: 12
                                    }

                                    MouseArea {
                                        id: rmMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: page._toggleWidgetInSection(modelData, secBlock.modelData.key)
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            Text {
                text: "Quick Add / Move Widgets"
                color: Theme.surfaceVariantText
                font.family: Theme.fontSans
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            Flow {
                width: parent.width
                spacing: 6

                Repeater {
                    model: Defaults.ALL_BAR_WIDGETS

                    delegate: Rectangle {
                        required property var modelData
                        readonly property string placed: page._widgetSection(modelData.id)

                        implicitWidth: chipRow.implicitWidth + 16
                        implicitHeight: 30
                        radius: Theme.pillRadius
                        color: placed.length > 0 ? Theme.primaryContainer : Theme.surfaceContainer
                        border.width: 1
                        border.color: placed.length > 0 ? Theme.withAlpha(Theme.primary, 0.35) : Theme.borderSubtle

                        Row {
                            id: chipRow
                            anchors.centerIn: parent
                            spacing: 5

                            Text {
                                text: modelData.label
                                color: placed.length > 0 ? Theme.primaryContainerText : Theme.surfaceVariantText
                                font.family: Theme.fontSans
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }

                            Text {
                                visible: placed.length > 0
                                text: `(${placed[0].toUpperCase()})`
                                color: Theme.primary
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (placed === "")
                                    page._toggleWidgetInSection(modelData.id, "right");
                                else if (placed === "left")
                                    page._toggleWidgetInSection(modelData.id, "center");
                                else if (placed === "center")
                                    page._toggleWidgetInSection(modelData.id, "right");
                                else
                                    page._toggleWidgetInSection(modelData.id, "right");
                            }
                        }
                    }
                }
            }
        }
    }
}
