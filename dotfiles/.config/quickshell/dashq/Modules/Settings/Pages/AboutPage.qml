import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import "../../../Common"
import ".."

Column {
    id: page
    spacing: 14

    property string userName: Quickshell.env("USER") || "user"
    property string hostName: "localhost"
    property string osName: "Void Linux"
    property string kernelVer: "—"
    property string compositorName: "MangoWC"
    property string compositorVer: "—"
    property string quickshellVer: "—"
    property string uptimeText: "—"
    property string ramText: "—"
    property real ramRatio: 0
    property string storageText: "—"
    property real storageRatio: 0
    property bool copied: false

    function refresh() {
        Paths.refreshFace();
        if (!infoProc.running)
            infoProc.running = true;
    }

    function _parseInfo(rawText) {
        const lines = (rawText || "").split("\n");
        for (let i = 0; i < lines.length; i++) {
            const idx = lines[i].indexOf("=");
            if (idx <= 0)
                continue;
            const key = lines[i].slice(0, idx).trim();
            const val = lines[i].slice(idx + 1).trim();
            if (!val)
                continue;
            if (key === "USER") userName = val;
            else if (key === "HOST") hostName = val;
            else if (key === "OS") osName = val;
            else if (key === "KERNEL") kernelVer = val;
            else if (key === "COMP_NAME") compositorName = val;
            else if (key === "COMP_VER") compositorVer = val;
            else if (key === "QS_VER") quickshellVer = val;
            else if (key === "UPTIME") uptimeText = val;
            else if (key === "RAM_TEXT") ramText = val;
            else if (key === "RAM_PCT") ramRatio = Math.max(0, Math.min(1, Number(val) / 100.0));
            else if (key === "DISK_TEXT") storageText = val;
            else if (key === "DISK_PCT") storageRatio = Math.max(0, Math.min(1, Number(val) / 100.0));
        }
    }

    function copySummary() {
        const summary = [
            `${userName}@${hostName}`,
            `OS: ${osName}`,
            `Kernel: ${kernelVer}`,
            `Compositor: ${compositorName} (${compositorVer})`,
            `Quickshell: ${quickshellVer}`,
            `Uptime: ${uptimeText}`,
            `Memory: ${ramText}`,
            `Storage (/): ${storageText}`
        ].join("\n");
        Quickshell.execDetached(["wl-copy", summary]);
        copied = true;
        copyResetTimer.restart();
    }

    Timer {
        id: copyResetTimer
        interval: 1800
        repeat: false
        onTriggered: page.copied = false
    }

    Process {
        id: infoProc
        command: [
            "sh", "-c",
            'printf "USER=%s\\n" "${USER:-$(id -un 2>/dev/null || echo user)}"; '
            + 'printf "HOST=%s\\n" "$(cat /etc/hostname 2>/dev/null || uname -n 2>/dev/null || echo localhost)"; '
            + 'os=$(grep -m1 "^PRETTY_NAME=" /etc/os-release 2>/dev/null | cut -d= -f2- | tr -d "\\"" || true); '
            + 'printf "OS=%s\\n" "${os:-Void Linux}"; '
            + 'printf "KERNEL=%s\\n" "$(uname -r 2>/dev/null || echo unknown)"; '
            + 'comp="${XDG_CURRENT_DESKTOP:-MangoWC}"; '
            + 'printf "COMP_NAME=%s\\n" "$comp"; '
            + 'cver=$(mango -v 2>/dev/null | head -n1 || mango --version 2>/dev/null | head -n1 || xbps-query -p pkgver mango 2>/dev/null || xbps-query -p pkgver mangowc 2>/dev/null || echo "unknown"); '
            + 'printf "COMP_VER=%s\\n" "$cver"; '
            + 'qver=$(quickshell --version 2>/dev/null | head -n1 || qs --version 2>/dev/null | head -n1 || echo "unknown"); '
            + 'printf "QS_VER=%s\\n" "$qver"; '
            + 'up=$(awk \'{s=int($1); d=int(s/86400); h=int((s%86400)/3600); m=int((s%3600)/60); if (d>0) printf "%dd %dh %dm", d, h, m; else if (h>0) printf "%dh %dm", h, m; else printf "%dm", m}\' /proc/uptime 2>/dev/null || echo "unknown"); '
            + 'printf "UPTIME=%s\\n" "$up"; '
            + 'awk \'/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} END{if (t>0){u=t-a; pct=int((u*100)/t); printf "RAM_TEXT=%.1f GiB / %.1f GiB (%d%%)\\nRAM_PCT=%d\\n", u/1048576, t/1048576, pct, pct}}\' /proc/meminfo 2>/dev/null || true; '
            + 'df -h / 2>/dev/null | awk \'NR==2{gsub(/%/,"",$5); printf "DISK_TEXT=%s / %s (%s%%)\\nDISK_PCT=%s\\n", $3, $2, $5, $5}\' || true'
        ]
        stdout: StdioCollector {
            onStreamFinished: page._parseInfo(text)
        }
    }

    Component.onCompleted: refresh()

    Column {
        width: parent.width
        spacing: 2

        Text {
            text: "About"
            color: Theme.surfaceText
            font.family: Theme.fontSans
            font.pixelSize: 21
            font.weight: Font.Bold
        }

        Text {
            text: "System, compositor, Quickshell, and Void Linux details."
            color: Theme.textMuted
            font.family: Theme.fontSans
            font.pixelSize: 13
        }
    }

    // Identity hero card
    Rectangle {
        width: parent.width
        implicitHeight: heroRow.implicitHeight + 32
        radius: Theme.radiusL
        color: Theme.surfaceContainerLow
        border.width: 1
        border.color: Theme.borderSubtle

        Item {
            id: heroRow
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            implicitHeight: Math.max(identityBlock.implicitHeight, heroActions.implicitHeight, 44)

            Row {
                id: identityBlock
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 14

                Rectangle {
                    width: 48
                    height: 48
                    radius: Theme.radiusM
                    color: Theme.primaryContainer
                    anchors.verticalCenter: parent.verticalCenter

                    Image {
                        id: aboutAvatarImg
                        anchors.fill: parent
                        fillMode: Image.PreserveAspectCrop
                        source: Paths.faceUrl
                        visible: false
                        asynchronous: true
                        cache: false
                    }

                    Rectangle {
                        id: aboutAvatarMask
                        anchors.fill: aboutAvatarImg
                        radius: Theme.radiusM
                        visible: false
                        layer.enabled: true
                    }

                    MultiEffect {
                        anchors.fill: aboutAvatarImg
                        source: aboutAvatarImg
                        visible: aboutAvatarImg.status === Image.Ready
                        maskEnabled: true
                        maskSource: aboutAvatarMask
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: aboutAvatarImg.status !== Image.Ready
                        text: ""
                        color: Theme.primaryContainerText
                        font.family: Theme.fontMono
                        font.pixelSize: 24
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: `${page.userName}@${page.hostName}`
                        color: Theme.surfaceText
                        font.family: Theme.fontMono
                        font.pixelSize: 18
                        font.weight: Font.Bold
                    }

                    Text {
                        text: `${page.osName} · dashq on Quickshell`
                        color: Theme.textMuted
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                    }
                }
            }

            Row {
                id: heroActions
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Rectangle {
                    implicitWidth: copyLbl.implicitWidth + 20
                    height: 32
                    radius: Theme.radiusS
                    color: page.copied
                        ? Theme.primaryContainer
                        : (copyMouse.containsMouse ? Theme.surfaceContainerHigh : Theme.surfaceContainer)
                    border.width: 1
                    border.color: page.copied ? Theme.primary : Theme.borderSubtle

                    Text {
                        id: copyLbl
                        anchors.centerIn: parent
                        text: page.copied ? "Copied!" : "Copy Info"
                        color: page.copied ? Theme.primaryContainerText : Theme.surfaceText
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: copyMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.copySummary()
                    }
                }

                Rectangle {
                    implicitWidth: refLbl.implicitWidth + 20
                    height: 32
                    radius: Theme.radiusS
                    color: refMouse.containsMouse ? Theme.surfaceContainerHigh : Theme.surfaceContainer
                    border.width: 1
                    border.color: Theme.borderSubtle

                    Text {
                        id: refLbl
                        anchors.centerIn: parent
                        text: "Refresh"
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: refMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.refresh()
                    }
                }
            }
        }
    }

    SettingSection {
        title: "Environment & Versions"

        Repeater {
            model: [
                { icon: "", label: "Distribution", value: page.osName },
                { icon: "󰌽", label: "Kernel", value: page.kernelVer },
                { icon: "󰕮", label: `Compositor (${page.compositorName})`, value: page.compositorVer },
                { icon: "󱓞", label: "Quickshell", value: page.quickshellVer },
                { icon: "󰅐", label: "Uptime", value: page.uptimeText }
            ]

            delegate: Column {
                required property var modelData
                required property int index
                width: parent.width

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.borderSubtle
                    visible: index > 0
                }

                Item {
                    width: parent.width
                    height: 38

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.icon
                            color: Theme.primary
                            font.family: Theme.fontMono
                            font.pixelSize: 15
                            width: 18
                            horizontalAlignment: Text.AlignHCenter
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.label
                            color: Theme.surfaceText
                            font.family: Theme.fontSans
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.value
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }
                }
            }
        }
    }

    SettingSection {
        title: "Memory & Storage"

        // RAM
        Column {
            width: parent.width
            spacing: 6
            topPadding: 2
            bottomPadding: 10

            Item {
                width: parent.width
                height: 20

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Memory (RAM)"
                    color: Theme.surfaceText
                    font.family: Theme.fontSans
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: page.ramText
                    color: Theme.surfaceVariantText
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: parent.width
                height: 8
                radius: Theme.pillRadius
                color: Theme.surfaceContainerHighest

                Rectangle {
                    height: parent.height
                    width: parent.width * page.ramRatio
                    radius: Theme.pillRadius
                    color: page.ramRatio > 0.85 ? Theme.error : Theme.primary

                    Behavior on width {
                        NumberAnimation { duration: Anims.fastSpatialMs }
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.borderSubtle
        }

        // Storage
        Column {
            width: parent.width
            spacing: 6
            topPadding: 10
            bottomPadding: 2

            Item {
                width: parent.width
                height: 20

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Storage (/)"
                    color: Theme.surfaceText
                    font.family: Theme.fontSans
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: page.storageText
                    color: Theme.surfaceVariantText
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: parent.width
                height: 8
                radius: Theme.pillRadius
                color: Theme.surfaceContainerHighest

                Rectangle {
                    height: parent.height
                    width: parent.width * page.storageRatio
                    radius: Theme.pillRadius
                    color: page.storageRatio > 0.9 ? Theme.error : Theme.secondary

                    Behavior on width {
                        NumberAnimation { duration: Anims.fastSpatialMs }
                    }
                }
            }
        }
    }
}
