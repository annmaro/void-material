import QtQuick
import Quickshell
import Quickshell.Io
import "../../../Common"
import ".."

BarPill {
    id: root

    property var barScreen: null
    property int activeTag: 1
    property var occupiedTags: ({})
    property int tagCount: 5

    function switchTag(tagIndex) {
        Quickshell.execDetached(["mmsg", "dispatch", `view,${tagIndex},0`]);
    }

    function parseTags(rawText) {
        if (!rawText || !rawText.trim())
            return;
        try {
            const parsed = JSON.parse(rawText);
            const list = parsed?.all_tags ?? [];
            const targetOutput = root.barScreen ? root.barScreen.name : "";
            let entry = list.find(m => targetOutput && m.monitor === targetOutput) || list[0];
            if (!entry || !Array.isArray(entry.tags))
                return;

            let nextActive = root.activeTag;
            const nextOccupied = {};
            let maxTag = 3;

            for (let i = 0; i < entry.tags.length; i++) {
                const t = entry.tags[i];
                const id = t.index;
                const active = !!t.is_active;
                const clients = t.client_count ?? 0;
                if (active)
                    nextActive = id;
                if (clients > 0 || active || id <= 3) {
                    if (id > maxTag)
                        maxTag = id;
                }
                if (clients > 0)
                    nextOccupied[id] = true;
            }
            root.activeTag = nextActive;
            root.occupiedTags = nextOccupied;
            root.tagCount = Math.min(9, Math.max(3, maxTag));
        } catch (e) {
            console.warn("dashq Workspaces: failed to parse mmsg tags:", e);
        }
    }

    Process {
        id: tagPollProc
        command: ["sh", "-c", "command -v mmsg >/dev/null 2>&1 && mmsg get all-tags || true"]
        stdout: StdioCollector {
            onStreamFinished: root.parseTags(text)
        }
    }

    Timer {
        interval: 250
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!tagPollProc.running)
                tagPollProc.running = true;
        }
    }

    Repeater {
        model: root.tagCount

        delegate: Item {
            required property int index
            readonly property int tagId: index + 1
            readonly property bool isActive: root.activeTag === tagId
            readonly property bool isOccupied: !!root.occupiedTags[tagId]

            width: Math.max(18, tagLabel.implicitWidth + 8)
            height: BarMetrics.barHeight
            anchors.verticalCenter: parent.verticalCenter

            Text {
                id: tagLabel
                anchors.centerIn: parent
                text: String(parent.tagId)
                color: {
                    if (parent.isActive)
                        return Theme.surfaceText;
                    if (parent.isOccupied)
                        return Theme.surfaceVariantText;
                    return Theme.withAlpha(Theme.outline, 0.50);
                }
                font.family: Theme.fontMono
                font.pixelSize: BarMetrics.widgetFontSize
                font.weight: parent.isActive ? Font.Bold : Font.Normal

                Behavior on color {
                    ColorAnimation { duration: Anims.fastEffectsMs }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.switchTag(parent.tagId)
            }
        }
    }
}
