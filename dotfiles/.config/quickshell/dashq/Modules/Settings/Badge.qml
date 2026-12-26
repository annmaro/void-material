import QtQuick
import "../../Common"

Rectangle {
    id: root

    property string text: ""
    property string tone: "neutral" // "neutral" | "accent" | "warning"

    implicitWidth: label.implicitWidth + 14
    implicitHeight: 20
    radius: Theme.pillRadius
    color: {
        if (tone === "accent")
            return Theme.primaryContainer;
        if (tone === "warning")
            return Theme.withAlpha(Theme.tertiary, 0.22);
        return Theme.surfaceContainerHighest;
    }
    border.width: 1
    border.color: {
        if (tone === "accent")
            return Theme.withAlpha(Theme.primary, 0.35);
        if (tone === "warning")
            return Theme.withAlpha(Theme.tertiary, 0.45);
        return Theme.borderSubtle;
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: {
            if (root.tone === "accent")
                return Theme.primaryContainerText;
            if (root.tone === "warning")
                return Theme.tertiary;
            return Theme.surfaceVariantText;
        }
        font.family: Theme.fontSans
        font.pixelSize: 11
        font.weight: Font.DemiBold
    }
}
