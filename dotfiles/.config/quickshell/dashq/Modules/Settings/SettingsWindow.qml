import QtQuick
import QtQuick.Controls
import Quickshell
import "../../Common"

FloatingWindow {
    id: win

    property string initialPage: "appearance"
    property string activePage: "appearance"

    readonly property var pages: [
        { id: "appearance", label: "Appearance", icon: "󰏘", source: "Pages/AppearancePage.qml" },
        { id: "bar", label: "Bar", icon: "󰕮", source: "Pages/BarPage.qml" },
        { id: "weather", label: "Weather", icon: "󰖕", source: "Pages/WeatherPage.qml" },
        { id: "lock", label: "Lock & Idle", icon: "󰌾", source: "Pages/LockPage.qml" },
        { id: "plugins", label: "Plugins", icon: "󰐱", source: "Pages/PluginsPage.qml" },
        { id: "about", label: "About", icon: "󰋼", source: "Pages/AboutPage.qml" }
    ]

    function activePageIndex() {
        for (let i = 0; i < pages.length; i++) {
            if (pages[i].id === activePage)
                return i;
        }
        return 0;
    }

    function stepPage(delta) {
        const count = pages.length;
        const nextIdx = (activePageIndex() + delta + count) % count;
        selectPage(pages[nextIdx].id);
    }

    function scrollBy(delta) {
        const maxY = Math.max(0, contentFlick.contentHeight - contentFlick.height);
        contentFlick.contentY = Math.max(0, Math.min(maxY, contentFlick.contentY + delta));
    }

    function scrollTo(pos) {
        const maxY = Math.max(0, contentFlick.contentHeight - contentFlick.height);
        contentFlick.contentY = Math.max(0, Math.min(maxY, pos));
    }

    function selectPage(pageId) {
        const key = String(pageId || "").trim().toLowerCase();
        for (let i = 0; i < pages.length; i++) {
            if (pages[i].id === key) {
                activePage = key;
                contentFlick.contentY = 0;
                return true;
            }
        }
        return false;
    }

    function activePageSource() {
        for (let i = 0; i < pages.length; i++) {
            if (pages[i].id === activePage)
                return pages[i].source;
        }
        return pages[0].source;
    }

    title: "dashq Settings"
    implicitWidth: 900
    implicitHeight: 700
    minimumSize: Qt.size(720, 520)
    color: Theme.background
    visible: true

    Component.onCompleted: selectPage(initialPage)
    onInitialPageChanged: selectPage(initialPage)

    Shortcut {
        sequence: "Escape"
        context: Qt.WindowShortcut
        onActivated: win.closed()
    }

    Shortcut { sequence: "Ctrl+1"; context: Qt.WindowShortcut; onActivated: win.selectPage("appearance") }
    Shortcut { sequence: "Ctrl+2"; context: Qt.WindowShortcut; onActivated: win.selectPage("bar") }
    Shortcut { sequence: "Ctrl+3"; context: Qt.WindowShortcut; onActivated: win.selectPage("weather") }
    Shortcut { sequence: "Ctrl+4"; context: Qt.WindowShortcut; onActivated: win.selectPage("lock") }
    Shortcut { sequence: "Ctrl+5"; context: Qt.WindowShortcut; onActivated: win.selectPage("plugins") }
    Shortcut { sequence: "Ctrl+6"; context: Qt.WindowShortcut; onActivated: win.selectPage("about") }
    Shortcut { sequence: "Ctrl+Tab"; context: Qt.WindowShortcut; onActivated: win.stepPage(1) }
    Shortcut { sequence: "Ctrl+Shift+Tab"; context: Qt.WindowShortcut; onActivated: win.stepPage(-1) }
    Shortcut { sequence: "Ctrl+Backtab"; context: Qt.WindowShortcut; onActivated: win.stepPage(-1) }
    Shortcut { sequence: "Alt+Down"; context: Qt.WindowShortcut; onActivated: win.stepPage(1) }
    Shortcut { sequence: "Alt+Up"; context: Qt.WindowShortcut; onActivated: win.stepPage(-1) }
    Shortcut { sequence: "Ctrl+PgDown"; context: Qt.WindowShortcut; onActivated: win.stepPage(1) }
    Shortcut { sequence: "Ctrl+PgUp"; context: Qt.WindowShortcut; onActivated: win.stepPage(-1) }

    FocusScope {
        id: rootFocus
        anchors.fill: parent
        focus: true

        Keys.onPressed: (event) => {
            if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
                return;
            if (event.key === Qt.Key_J || event.key === Qt.Key_Down) {
                win.scrollBy(90);
                event.accepted = true;
            } else if (event.key === Qt.Key_K || event.key === Qt.Key_Up) {
                win.scrollBy(-90);
                event.accepted = true;
            } else if (event.key === Qt.Key_PageDown) {
                win.scrollBy(Math.max(200, contentFlick.height * 0.8));
                event.accepted = true;
            } else if (event.key === Qt.Key_PageUp) {
                win.scrollBy(-Math.max(200, contentFlick.height * 0.8));
                event.accepted = true;
            } else if (event.key === Qt.Key_Home || (event.key === Qt.Key_G && !(event.modifiers & Qt.ShiftModifier))) {
                win.scrollTo(0);
                event.accepted = true;
            } else if (event.key === Qt.Key_End || (event.key === Qt.Key_G && (event.modifiers & Qt.ShiftModifier))) {
                win.scrollTo(contentFlick.contentHeight);
                event.accepted = true;
            }
        }

    // Sidebar
    Rectangle {
        id: sidebar
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 216
        color: Theme.surfaceContainerLow

        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: Theme.borderSubtle
        }

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 14
            spacing: 14

            // Header
            Row {
                spacing: 10
                leftPadding: 4

                Rectangle {
                    width: 30
                    height: 30
                    radius: Theme.radiusS
                    color: Theme.primaryContainer
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        anchors.centerIn: parent
                        text: "󰒓"
                        color: Theme.primaryContainerText
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Text {
                        text: "dashq"
                        color: Theme.surfaceText
                        font.family: Theme.fontSans
                        font.pixelSize: 16
                        font.weight: Font.Bold
                    }

                    Text {
                        text: Theme.usingMatugen
                            ? (SessionData.isLightMode ? "Matugen · Light" : "Matugen · Dark")
                            : (SessionData.isLightMode ? "Static · Light" : "Static · Dark")
                        color: Theme.textMuted
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            // Nav items
            Column {
                width: parent.width
                spacing: 4

                Repeater {
                    model: win.pages

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool isActive: win.activePage === modelData.id

                        width: parent.width
                        height: 40
                        radius: Theme.radiusS
                        color: isActive
                            ? Theme.primaryContainer
                            : (navMouse.containsMouse ? Theme.surfaceContainer : "transparent")

                        Behavior on color {
                            ColorAnimation { duration: Anims.fastEffectsMs }
                        }

                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 10

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.icon
                                color: parent.parent.isActive ? Theme.primaryContainerText : Theme.surfaceVariantText
                                font.family: Theme.fontMono
                                font.pixelSize: 16
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.label
                                color: parent.parent.isActive ? Theme.primaryContainerText : Theme.surfaceText
                                font.family: Theme.fontSans
                                font.pixelSize: 14
                                font.weight: parent.parent.isActive ? Font.DemiBold : Font.Medium
                            }
                        }

                        MouseArea {
                            id: navMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.selectPage(modelData.id)
                        }
                    }
                }
            }
        }

        // Bottom explicit shell reload action
        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 14
            spacing: 8

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Ctrl+1–6 · j/k · Esc"
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: 10
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            Rectangle {
                width: parent.width
                height: 36
                radius: Theme.radiusS
                color: reloadMouse.containsMouse ? Theme.surfaceContainerHigh : Theme.surfaceContainer
                border.width: 1
                border.color: Theme.borderSubtle

                Row {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰑓"
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Reload dashq"
                        color: Theme.surfaceVariantText
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }
                }

                MouseArea {
                    id: reloadMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        SettingsData.save();
                        Quickshell.execDetached(["sh", "-c", "quickshell kill -c dashq; quickshell -c dashq -d"]);
                    }
                }
            }
        }
    }

    // Main content area
    Flickable {
        id: contentFlick
        anchors.left: sidebar.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        contentWidth: width
        contentHeight: pageLoader.item ? pageLoader.item.implicitHeight + 40 : 0
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
        }

        Loader {
            id: pageLoader
            x: 20
            y: 20
            width: Math.max(0, contentFlick.width - 40)
            source: win.activePageSource()
        }
    }
    }
}
