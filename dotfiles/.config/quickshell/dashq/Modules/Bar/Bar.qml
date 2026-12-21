import QtQuick
import Quickshell
import "../../Common"

Item {
    id: root

    readonly property var barConfig: SettingsData.bar

    ScriptModel {
        id: leftModel
        values: root.barConfig?.leftWidgets ?? []
    }

    ScriptModel {
        id: centerModel
        values: root.barConfig?.centerWidgets ?? []
    }

    ScriptModel {
        id: rightModel
        values: root.barConfig?.rightWidgets ?? []
    }

    Variants {
        model: Quickshell.screens

        delegate: BarWindow {
            required property var modelData
            screen: modelData
            leftWidgetsModel: leftModel
            centerWidgetsModel: centerModel
            rightWidgetsModel: rightModel
        }
    }
}
