import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Polkit
import Quickshell.Wayland
import Quickshell.Widgets
import "../Common" as Common

Item {
    id: root

    // Set to true temporarily to preview the dialog without triggering pkexec.
    property bool preview: false

    // D-Bus listener path for the Polkit agent.
    property string agentPath: "/org/quickshell/Polkit"

    property bool showPassword: false
    property bool submitting: false
    property string localError: ""
    property bool showIdentityMenu: false
    property string focusedControl: "password"
    property int highlightedIdentityIndex: 0

    readonly property var activeFlow: polkitAgent.flow
    readonly property bool dialogVisible: root.preview || (polkitAgent.isActive && activeFlow !== null)
    readonly property string currentUser: Quickshell.env("USER") || ""
    readonly property bool showUserFace: Common.Paths.faceUrl !== ""
        && root.currentIdentityLabel() === root.currentUser

    onDialogVisibleChanged: {
        if (dialogVisible)
            Common.Paths.refreshFace();
    }

    readonly property string displayTitle: "Authentication Required"
    readonly property string displayMessage: {
        if (root.preview)
            return "Authentication is required to run '/usr/bin/env' as the super user.";
        if (activeFlow && activeFlow.message && activeFlow.message.length > 0)
            return activeFlow.message;
        return "Administrator privileges are required to perform this action.";
    }
    readonly property string displayPrompt: {
        if (root.preview)
            return "Password";
        if (!activeFlow || !activeFlow.inputPrompt)
            return "Password";
        const cleaned = activeFlow.inputPrompt.trim().replace(/:$/, "");
        return cleaned.length > 0 ? cleaned : "Password";
    }
    readonly property bool needsResponse: root.preview || (activeFlow ? activeFlow.isResponseRequired : false)
    readonly property bool revealInput: root.showPassword || (activeFlow ? activeFlow.responseVisible : false)

    readonly property string statusText: {
        if (root.localError.length > 0)
            return root.localError;
        if (activeFlow && activeFlow.supplementaryMessage && activeFlow.supplementaryMessage.length > 0)
            return activeFlow.supplementaryMessage;
        return "";
    }
    readonly property bool statusIsError: {
        if (root.localError.length > 0)
            return true;
        return activeFlow ? (activeFlow.supplementaryIsError || activeFlow.failed) : false;
    }

    readonly property var identityList: {
        if (root.preview)
            return [{ displayName: "annmaro" }, { displayName: "root" }];
        return activeFlow && activeFlow.identities ? activeFlow.identities : [];
    }

    function identityLabel(identity) {
        if (!identity)
            return "user";
        if (identity.displayName !== undefined && identity.displayName !== "")
            return String(identity.displayName);
        if (identity.name !== undefined && identity.name !== "")
            return String(identity.name);
        return String(identity);
    }

    function currentIdentityLabel() {
        if (root.preview)
            return "annmaro";
        if (activeFlow && activeFlow.selectedIdentity)
            return identityLabel(activeFlow.selectedIdentity);
        if (identityList.length > 0)
            return identityLabel(identityList[0]);
        return "";
    }

    function resolvedIconPath() {
        if (root.preview || !activeFlow || !activeFlow.iconName)
            return "";
        return Quickshell.iconPath(activeFlow.iconName, true);
    }

    function resetState() {
        root.showPassword = false;
        root.submitting = false;
        root.localError = "";
        root.showIdentityMenu = false;
        root.highlightedIdentityIndex = 0;
        root.focusedControl = "password";
        if (passwordField)
            passwordField.text = "";
    }

    function focusOrder() {
        const order = [];
        if (root.identityList.length > 1)
            order.push("identity");
        if (root.needsResponse) {
            order.push("password");
            if (!(root.activeFlow && root.activeFlow.responseVisible))
                order.push("eye");
        }
        order.push("cancel");
        if (root.needsResponse && !root.submitting && passwordField && passwordField.text.length > 0)
            order.push("auth");
        return order;
    }

    function applyControlFocus(name) {
        root.focusedControl = name;
        if (name === "password" && root.needsResponse && passwordField) {
            passwordField.forceActiveFocus();
        } else if (dialogKeyScope) {
            dialogKeyScope.forceActiveFocus();
        }
    }

    function moveFocus(delta) {
        const order = focusOrder();
        if (order.length === 0)
            return;
        const idx = order.indexOf(root.focusedControl);
        const nextIdx = idx === -1
            ? 0
            : (idx + delta + order.length) % order.length;
        applyControlFocus(order[nextIdx]);
    }

    function toggleIdentityMenu() {
        if (root.identityList.length <= 1)
            return;
        root.showIdentityMenu = !root.showIdentityMenu;
        if (root.showIdentityMenu) {
            const current = root.currentIdentityLabel();
            let found = 0;
            for (let i = 0; i < root.identityList.length; i++) {
                if (root.identityLabel(root.identityList[i]) === current) {
                    found = i;
                    break;
                }
            }
            root.highlightedIdentityIndex = found;
            applyControlFocus("identity");
        } else {
            focusInput();
        }
    }

    function selectIdentityAt(index) {
        if (index < 0 || index >= root.identityList.length)
            return;
        const modelData = root.identityList[index];
        if (!root.preview && root.activeFlow) {
            root.activeFlow.selectedIdentity = modelData;
        }
        root.showIdentityMenu = false;
        focusInput();
    }

    function handleEscape() {
        if (root.showIdentityMenu) {
            root.showIdentityMenu = false;
            focusInput();
            return;
        }
        root.cancelAuth();
    }

    function activateFocusedControl() {
        switch (root.focusedControl) {
        case "identity":
            if (root.showIdentityMenu) {
                selectIdentityAt(root.highlightedIdentityIndex);
            } else {
                toggleIdentityMenu();
            }
            break;
        case "eye":
            root.showPassword = !root.showPassword;
            break;
        case "cancel":
            root.cancelAuth();
            break;
        case "auth":
            root.submitAuth();
            break;
        case "password":
            root.submitAuth();
            break;
        }
    }

    function focusInput() {
        if (!root.dialogVisible)
            return;
        if (root.needsResponse && passwordField) {
            applyControlFocus("password");
        } else if (dialogKeyScope) {
            applyControlFocus("cancel");
        }
    }

    function submitAuth() {
        if (!root.needsResponse || root.submitting)
            return;
        const value = passwordField.text;
        if (value.length === 0)
            return;

        if (root.preview) {
            root.submitting = true;
            previewResetTimer.restart();
            return;
        }

        if (!activeFlow)
            return;

        root.localError = "";
        root.submitting = true;
        activeFlow.submit(value);
        passwordField.text = "";
    }

    function cancelAuth() {
        if (root.preview) {
            root.preview = false;
            resetState();
            return;
        }
        if (activeFlow) {
            activeFlow.cancelAuthenticationRequest();
        }
        resetState();
    }

    function triggerShake() {
        shakeAnim.restart();
    }

    Timer {
        id: previewResetTimer
        interval: 650
        onTriggered: {
            root.submitting = false;
            root.localError = "Incorrect password. Please try again.";
            passwordField.text = "";
            root.triggerShake();
            root.focusInput();
        }
    }

    Timer {
        id: focusTimer
        interval: 40
        onTriggered: root.focusInput()
    }

    PolkitAgent {
        id: polkitAgent
        path: root.agentPath

        onAuthenticationRequestStarted: {
            root.resetState();
            focusTimer.restart();
        }

        onIsActiveChanged: {
            if (!isActive) {
                root.resetState();
            } else {
                focusTimer.restart();
            }
        }
    }

    Connections {
        target: root.activeFlow
        ignoreUnknownSignals: true

        function onIsResponseRequiredChanged() {
            if (root.activeFlow && root.activeFlow.isResponseRequired) {
                root.submitting = false;
                focusTimer.restart();
            }
        }

        function onAuthenticationFailed() {
            root.submitting = false;
            root.localError = (root.activeFlow && root.activeFlow.supplementaryMessage)
                ? root.activeFlow.supplementaryMessage
                : "Authentication failed. Please try again.";
            passwordField.text = "";
            root.triggerShake();
            focusTimer.restart();
        }

        function onAuthenticationSucceeded() {
            root.resetState();
        }

        function onAuthenticationRequestCancelled() {
            root.resetState();
        }
    }

    PanelWindow {
        id: overlayWindow
        visible: root.dialogVisible
        color: "transparent"

        WlrLayershell.namespace: "dash-polkit"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.dialogVisible
            ? WlrKeyboardFocus.Exclusive
            : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        onVisibleChanged: {
            if (visible)
                focusTimer.restart();
        }

        // Translucent backdrop scrim
        Rectangle {
            anchors.fill: parent
            color: Theme.scrim
            opacity: root.dialogVisible ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
        }

        // Keyboard navigation scope
        Item {
            id: dialogKeyScope
            anchors.fill: parent
            focus: true

            Keys.onEscapePressed: root.handleEscape()
            Keys.onTabPressed: (event) => {
                if (root.showIdentityMenu)
                    root.showIdentityMenu = false;
                root.moveFocus(1);
                event.accepted = true;
            }
            Keys.onBacktabPressed: (event) => {
                if (root.showIdentityMenu)
                    root.showIdentityMenu = false;
                root.moveFocus(-1);
                event.accepted = true;
            }
            Keys.onUpPressed: (event) => {
                if (root.showIdentityMenu && root.identityList.length > 0) {
                    root.highlightedIdentityIndex =
                        (root.highlightedIdentityIndex - 1 + root.identityList.length)
                        % root.identityList.length;
                    event.accepted = true;
                }
            }
            Keys.onDownPressed: (event) => {
                if (root.showIdentityMenu && root.identityList.length > 0) {
                    root.highlightedIdentityIndex =
                        (root.highlightedIdentityIndex + 1) % root.identityList.length;
                    event.accepted = true;
                }
            }
            Keys.onLeftPressed: (event) => {
                if (root.focusedControl === "auth") {
                    root.applyControlFocus("cancel");
                    event.accepted = true;
                }
            }
            Keys.onRightPressed: (event) => {
                if (root.focusedControl === "cancel" && authButton.canSubmit) {
                    root.applyControlFocus("auth");
                    event.accepted = true;
                }
            }
            Keys.onReturnPressed: (event) => {
                root.activateFocusedControl();
                event.accepted = true;
            }
            Keys.onEnterPressed: (event) => {
                root.activateFocusedControl();
                event.accepted = true;
            }
            Keys.onSpacePressed: (event) => {
                if (root.focusedControl !== "password") {
                    root.activateFocusedControl();
                    event.accepted = true;
                }
            }

            // Centered dialog container (with shake offset)
            Item {
                id: cardAnchor
                width: Theme.cardWidth
                height: card.height
                anchors.centerIn: parent

                property real shakeOffset: 0
                transform: Translate { x: cardAnchor.shakeOffset }

                SequentialAnimation {
                    id: shakeAnim
                    NumberAnimation { target: cardAnchor; property: "shakeOffset"; to: -10; duration: 45; easing.type: Easing.OutQuad }
                    NumberAnimation { target: cardAnchor; property: "shakeOffset"; to: 10; duration: 60; easing.type: Easing.InOutQuad }
                    NumberAnimation { target: cardAnchor; property: "shakeOffset"; to: -7; duration: 55; easing.type: Easing.InOutQuad }
                    NumberAnimation { target: cardAnchor; property: "shakeOffset"; to: 7; duration: 50; easing.type: Easing.InOutQuad }
                    NumberAnimation { target: cardAnchor; property: "shakeOffset"; to: -3; duration: 45; easing.type: Easing.InOutQuad }
                    NumberAnimation { target: cardAnchor; property: "shakeOffset"; to: 0; duration: 40; easing.type: Easing.OutQuad }
                }

                // Soft layered drop shadow
                Rectangle {
                    anchors.fill: card
                    anchors.topMargin: 16
                    anchors.leftMargin: -4
                    anchors.rightMargin: -4
                    anchors.bottomMargin: -16
                    radius: Theme.cardRadius + 4
                    color: "#38000000"
                }
                Rectangle {
                    anchors.fill: card
                    anchors.topMargin: 6
                    anchors.leftMargin: -1
                    anchors.rightMargin: -1
                    anchors.bottomMargin: -6
                    radius: Theme.cardRadius + 1
                    color: "#4d000000"
                }

                // Main Soteria-inspired dialog card
                Rectangle {
                    id: card
                    width: Theme.cardWidth
                    height: cardContent.implicitHeight + Theme.cardPadding * 2
                    radius: Theme.cardRadius
                    color: Theme.surface
                    border.width: 1
                    border.color: Theme.borderSubtle

                    scale: root.dialogVisible ? 1.0 : 0.96
                    opacity: root.dialogVisible ? 1.0 : 0.0

                    Behavior on scale {
                        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                    }
                    Behavior on opacity {
                        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                    }

                    ColumnLayout {
                        id: cardContent
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            margins: Theme.cardPadding
                        }
                        spacing: 20

                        // Icon badge (centered, Adwaita/Soteria style)
                        Rectangle {
                            Layout.alignment: Qt.AlignHCenter
                            width: 72
                            height: 72
                            radius: Theme.pillRadius
                            color: root.statusIsError ? Theme.errorBg : Theme.badgeBg
                            border.width: 1
                            border.color: root.statusIsError ? Theme.errorBorder : Theme.badgeBorder

                            Behavior on color {
                                ColorAnimation { duration: 180 }
                            }
                            Behavior on border.color {
                                ColorAnimation { duration: 180 }
                            }

                            IconImage {
                                id: appIcon
                                anchors.centerIn: parent
                                width: 38
                                height: 38
                                source: root.resolvedIconPath()
                                visible: source.toString().length > 0 && status === Image.Ready
                            }

                            // Pure QML padlock fallback (always sharp regardless of icon theme)
                            Item {
                                anchors.centerIn: parent
                                width: 30
                                height: 32
                                visible: !appIcon.visible

                                // Shackle
                                Rectangle {
                                    width: 18
                                    height: 18
                                    radius: 9
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: 0
                                    color: "transparent"
                                    border.width: 3
                                    border.color: root.statusIsError ? Theme.error : Theme.accent
                                }

                                // Lock body
                                Rectangle {
                                    width: 28
                                    height: 19
                                    radius: 5
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    color: root.statusIsError ? Theme.error : Theme.accent

                                    // Keyhole dot + slot
                                    Rectangle {
                                        width: 5
                                        height: 5
                                        radius: 2.5
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        y: 5
                                        color: Theme.surface
                                    }
                                    Rectangle {
                                        width: 2.5
                                        height: 5
                                        radius: 1.25
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        y: 9
                                        color: Theme.surface
                                    }
                                }
                            }
                        }

                        // Heading & polkit message
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                Layout.fillWidth: true
                                text: root.displayTitle
                                color: Theme.textPrimary
                                font.family: Theme.fontSans
                                font.pixelSize: 24
                                font.weight: Font.DemiBold
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Text {
                                Layout.fillWidth: true
                                text: root.displayMessage
                                color: Theme.textSecondary
                                font.family: Theme.fontSans
                                font.pixelSize: 16
                                lineHeight: 1.35
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }

                        // Identity chip / selector
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            visible: root.currentIdentityLabel().length > 0

                            Rectangle {
                                id: identityChip
                                Layout.alignment: Qt.AlignHCenter
                                implicitWidth: identityRow.implicitWidth + 28
                                height: 36
                                radius: Theme.pillRadius
                                color: identityMouse.containsMouse && root.identityList.length > 1
                                    ? Theme.surfaceHover
                                    : Theme.surfaceElevated
                                border.width: root.focusedControl === "identity" && root.identityList.length > 1 ? 2 : 1
                                border.color: root.focusedControl === "identity" && root.identityList.length > 1
                                    ? Theme.accent
                                    : Theme.borderSubtle

                                RowLayout {
                                    id: identityRow
                                    anchors.centerIn: parent
                                    spacing: 10

                                    // Mini avatar circle
                                    Rectangle {
                                        width: 22
                                        height: 22
                                        radius: Theme.pillRadius
                                        color: Theme.badgeBg

                                        Image {
                                            id: polkitAvatarImg
                                            anchors.fill: parent
                                            fillMode: Image.PreserveAspectCrop
                                            source: root.showUserFace ? Common.Paths.faceUrl : ""
                                            visible: false
                                            asynchronous: true
                                            cache: false
                                        }

                                        Rectangle {
                                            id: polkitAvatarMask
                                            anchors.fill: polkitAvatarImg
                                            radius: width / 2
                                            visible: false
                                            layer.enabled: true
                                        }

                                        MultiEffect {
                                            anchors.fill: polkitAvatarImg
                                            source: polkitAvatarImg
                                            visible: root.showUserFace && polkitAvatarImg.status === Image.Ready
                                            maskEnabled: true
                                            maskSource: polkitAvatarMask
                                        }

                                        Text {
                                            anchors.centerIn: parent
                                            visible: !(root.showUserFace && polkitAvatarImg.status === Image.Ready)
                                            text: root.currentIdentityLabel().charAt(0).toUpperCase()
                                            color: Theme.accent
                                            font.family: Theme.fontSans
                                            font.pixelSize: 12
                                            font.weight: Font.Bold
                                        }
                                    }

                                    Text {
                                        text: root.currentIdentityLabel()
                                        color: Theme.textPrimary
                                        font.family: Theme.fontSans
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                    }

                                    Text {
                                        visible: root.identityList.length > 1
                                        text: root.showIdentityMenu ? "▴" : "▾"
                                        color: Theme.textMuted
                                        font.pixelSize: 12
                                    }
                                }

                                MouseArea {
                                    id: identityMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: root.identityList.length > 1
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: root.toggleIdentityMenu()
                                }
                            }

                            // Expandable identity picker when multiple identities exist
                            Rectangle {
                                Layout.fillWidth: true
                                visible: root.showIdentityMenu && root.identityList.length > 1
                                implicitHeight: identityOptions.implicitHeight + 8
                                radius: Theme.inputRadius
                                color: Theme.inputBackground
                                border.width: 1
                                border.color: Theme.borderSubtle

                                ColumnLayout {
                                    id: identityOptions
                                    anchors {
                                        fill: parent
                                        margins: 4
                                    }
                                    spacing: 2

                                    Repeater {
                                        model: root.identityList
                                        delegate: Rectangle {
                                            required property var modelData
                                            required property int index
                                            Layout.fillWidth: true
                                            height: 38
                                            radius: 8
                                            color: (optMouse.containsMouse || index === root.highlightedIdentityIndex)
                                                ? Theme.surfaceHover
                                                : "transparent"

                                            RowLayout {
                                                anchors {
                                                    fill: parent
                                                    leftMargin: 12
                                                    rightMargin: 12
                                                }
                                                Text {
                                                    Layout.fillWidth: true
                                                    text: root.identityLabel(modelData)
                                                    color: Theme.textPrimary
                                                    font.family: Theme.fontSans
                                                    font.pixelSize: 15
                                                }
                                                Text {
                                                    visible: root.identityLabel(modelData) === root.currentIdentityLabel()
                                                    text: "✓"
                                                    color: Theme.accent
                                                    font.pixelSize: 14
                                                    font.weight: Font.Bold
                                                }
                                            }

                                            MouseArea {
                                                id: optMouse
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onEntered: root.highlightedIdentityIndex = index
                                                onClicked: root.selectIdentityAt(index)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Password / response input (GtkPasswordEntry style)
                        Rectangle {
                            id: inputBox
                            Layout.fillWidth: true
                            Layout.topMargin: 2
                            height: Theme.inputHeight
                            radius: Theme.inputRadius
                            color: Theme.inputBackground
                            visible: root.needsResponse
                            border.width: passwordField.activeFocus || root.statusIsError ? 2 : 1
                            border.color: {
                                if (root.statusIsError)
                                    return Theme.error;
                                if (passwordField.activeFocus)
                                    return Theme.accent;
                                return Theme.borderSubtle;
                            }

                            Behavior on border.color {
                                ColorAnimation { duration: 140 }
                            }

                            RowLayout {
                                anchors {
                                    fill: parent
                                    leftMargin: 14
                                    rightMargin: 8
                                }
                                spacing: 8

                                Item {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.displayPrompt
                                        color: Theme.textMuted
                                        font.family: Theme.fontSans
                                        font.pixelSize: 17
                                        visible: passwordField.text.length === 0
                                    }

                                    TextInput {
                                        id: passwordField
                                        anchors {
                                            left: parent.left
                                            right: parent.right
                                            verticalCenter: parent.verticalCenter
                                        }
                                        color: Theme.textPrimary
                                        selectionColor: Theme.accent
                                        selectedTextColor: Theme.accentText
                                        font.family: Theme.fontSans
                                        font.pixelSize: (!root.revealInput && text.length > 0) ? 20 : 17
                                        font.letterSpacing: (!root.revealInput && text.length > 0) ? 3 : 0
                                        echoMode: root.revealInput ? TextInput.Normal : TextInput.Password
                                        passwordCharacter: "●"
                                        selectByMouse: true
                                        enabled: !root.submitting
                                        clip: true

                                        onActiveFocusChanged: {
                                            if (activeFocus)
                                                root.focusedControl = "password";
                                        }

                                        onTextEdited: {
                                            if (root.localError.length > 0)
                                                root.localError = "";
                                        }

                                        Keys.onReturnPressed: root.submitAuth()
                                        Keys.onEnterPressed: root.submitAuth()
                                        Keys.onEscapePressed: root.handleEscape()
                                        Keys.onTabPressed: (event) => {
                                            root.moveFocus(1);
                                            event.accepted = true;
                                        }
                                        Keys.onBacktabPressed: (event) => {
                                            root.moveFocus(-1);
                                            event.accepted = true;
                                        }
                                    }
                                }

                                // Show/hide password toggle
                                Rectangle {
                                    visible: !(root.activeFlow && root.activeFlow.responseVisible)
                                    width: 36
                                    height: 36
                                    radius: 8
                                    color: eyeMouse.containsMouse ? Theme.surfaceHover : "transparent"
                                    border.width: root.focusedControl === "eye" ? 2 : 0
                                    border.color: Theme.accent

                                    Canvas {
                                        id: eyeIcon
                                        anchors.centerIn: parent
                                        width: 22
                                        height: 22
                                        opacity: eyeMouse.containsMouse || root.focusedControl === "eye" ? 1.0 : 0.82

                                        property bool slashed: root.showPassword
                                        property color strokeColor: "#ffffff"

                                        onSlashedChanged: requestPaint()
                                        onStrokeColorChanged: requestPaint()

                                        onPaint: {
                                            const ctx = getContext("2d");
                                            ctx.reset();

                                            const w = width;
                                            const h = height;
                                            const cx = w / 2;
                                            const cy = h / 2;

                                            ctx.strokeStyle = strokeColor;
                                            ctx.lineWidth = 1.8;
                                            ctx.lineCap = "round";
                                            ctx.lineJoin = "round";

                                            // Eye outline
                                            ctx.beginPath();
                                            ctx.moveTo(2, cy);
                                            ctx.quadraticCurveTo(cx, 3.2, w - 2, cy);
                                            ctx.quadraticCurveTo(cx, h - 3.2, 2, cy);
                                            ctx.closePath();
                                            ctx.stroke();

                                            // Iris / pupil
                                            ctx.beginPath();
                                            ctx.arc(cx, cy, 3.0, 0, Math.PI * 2);
                                            ctx.stroke();

                                            // Slash when password is visible (click to hide)
                                            if (slashed) {
                                                ctx.globalCompositeOperation = "destination-out";
                                                ctx.lineWidth = 3.8;
                                                ctx.beginPath();
                                                ctx.moveTo(3.5, h - 3.5);
                                                ctx.lineTo(w - 3.5, 3.5);
                                                ctx.stroke();

                                                ctx.globalCompositeOperation = "source-over";
                                                ctx.strokeStyle = strokeColor;
                                                ctx.lineWidth = 1.8;
                                                ctx.beginPath();
                                                ctx.moveTo(3.5, h - 3.5);
                                                ctx.lineTo(w - 3.5, 3.5);
                                                ctx.stroke();
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: eyeMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            root.showPassword = !root.showPassword;
                                            root.applyControlFocus("password");
                                        }
                                    }
                                }
                            }
                        }

                        // Supplementary / error status message
                        Rectangle {
                            Layout.fillWidth: true
                            visible: root.statusText.length > 0
                            implicitHeight: statusLabel.implicitHeight + 14
                            radius: Theme.inputRadius
                            color: root.statusIsError ? Theme.errorBg : Theme.infoBg
                            border.width: 1
                            border.color: root.statusIsError ? Theme.errorBorder : Theme.borderSubtle

                            Text {
                                id: statusLabel
                                anchors {
                                    fill: parent
                                    leftMargin: 12
                                    rightMargin: 12
                                    topMargin: 7
                                    bottomMargin: 7
                                }
                                text: root.statusText
                                color: root.statusIsError ? Theme.error : Theme.textSecondary
                                font.family: Theme.fontSans
                                font.pixelSize: 14
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }

                        // Action buttons row (Cancel / Authenticate)
                        RowLayout {
                            Layout.fillWidth: true
                            Layout.topMargin: 4
                            spacing: 10

                            // Cancel button
                            Rectangle {
                                Layout.fillWidth: true
                                height: Theme.buttonHeight
                                radius: Theme.buttonRadius
                                color: {
                                    if (cancelMouse.pressed)
                                        return Theme.surfacePressed;
                                    if (cancelMouse.containsMouse)
                                        return Theme.surfaceHover;
                                    return Theme.surfaceElevated;
                                }
                                border.width: root.focusedControl === "cancel" ? 2 : 1
                                border.color: root.focusedControl === "cancel" ? Theme.accent : Theme.borderSubtle

                                Behavior on color {
                                    ColorAnimation { duration: 100 }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "Cancel"
                                    color: Theme.textPrimary
                                    font.family: Theme.fontSans
                                    font.pixelSize: 16
                                    font.weight: Font.Medium
                                }

                                MouseArea {
                                    id: cancelMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.cancelAuth()
                                }
                            }

                            // Authenticate primary button
                            Rectangle {
                                id: authButton
                                Layout.fillWidth: true
                                height: Theme.buttonHeight
                                radius: Theme.buttonRadius

                                readonly property bool canSubmit: root.needsResponse
                                    && !root.submitting
                                    && passwordField.text.length > 0

                                color: {
                                    if (!canSubmit && !root.submitting)
                                        return Theme.surfaceElevated;
                                    if (authMouse.pressed)
                                        return Theme.accentPressed;
                                    if (authMouse.containsMouse)
                                        return Theme.accentHover;
                                    return Theme.accent;
                                }
                                border.width: root.focusedControl === "auth" ? 2 : 0
                                border.color: Theme.textPrimary
                                opacity: (!canSubmit && !root.submitting) ? 0.55 : 1.0

                                Behavior on color {
                                    ColorAnimation { duration: 100 }
                                }
                                Behavior on opacity {
                                    NumberAnimation { duration: 120 }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: root.submitting ? "Verifying..." : "Authenticate"
                                    color: (authButton.canSubmit || root.submitting)
                                        ? Theme.accentText
                                        : Theme.textMuted
                                    font.family: Theme.fontSans
                                    font.pixelSize: 16
                                    font.weight: Font.DemiBold
                                }

                                MouseArea {
                                    id: authMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: authButton.canSubmit
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: root.submitAuth()
                                }
                            }
                        }

                    }
                }
            }
        }
    }
}
