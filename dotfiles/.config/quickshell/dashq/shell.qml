import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import "./Common"
import "./Services"
import "./Modules/Bar"
import "./Modules/Popups"
import "./Modules/Lock"
import "./Modules/Settings" as Settings
import "./dash-polkit" as Polkit

ShellRoot {
    id: root

    property string settingsInitialPage: "appearance"
    readonly property var validSettingsPages: ["appearance", "bar", "weather", "lock", "plugins", "about"]

    function openSettings(page) {
        if (page) {
            const key = String(page).trim().toLowerCase();
            if (validSettingsPages.indexOf(key) >= 0)
                settingsInitialPage = key;
        }
        settingsLoader.active = true;
    }

    function closeSettings() {
        settingsLoader.active = false;
    }

    function toggleSettings() {
        settingsLoader.active = !settingsLoader.active;
    }

    Component.onCompleted: {
        // Pre-warm SystemTray and MatugenService at root level (mirrors dux-shell shell.qml).
        void SystemTray.items;
        void MatugenService.available;
        void NotificationService.count;
        void WeatherService.loaded;
        void Theme.surface;
    }

    // Floating pill bar across all monitors
    Bar {
        id: bar
    }

    // Popups (calendar, weather) + click-outside backdrop
    PopupHost {
        id: popups
    }

    // Synchronous Polkit agent (avoid async Loader incubation issues with Connections)
    Polkit.DashPolkit {
        id: polkit
    }

    // Native Wayland session lock (Hyprlock-style)
    LockScreen {
        id: lockScreen
    }

    // Lazy-loaded settings window (unloaded when closed)
    LazyLoader {
        id: settingsLoader
        active: false

        component: Settings.SettingsWindow {
            initialPage: root.settingsInitialPage
            onClosed: settingsLoader.active = false
        }
    }

    Connections {
        target: PopupState
        function onSettingsOpenRequested(page) {
            root.openSettings(page);
        }
    }

    function setMonitorsAwake(awake) {
        const cmd = awake ? "wakeup_monitor" : "sleep_monitor";
        const screens = Quickshell.screens;
        for (let i = 0; i < screens.length; i++) {
            const name = screens[i] ? screens[i].name : "";
            if (name) {
                Quickshell.execDetached(["mmsg", "dispatch", `${cmd},${name}`]);
            }
        }
    }

    // Idle timers driven by SettingsData.lock
    IdleMonitor {
        id: idleLockMonitor
        timeout: Math.max(30, SettingsData.lock?.idleLockSeconds ?? 600)
        respectInhibitors: true
        onIsIdleChanged: {
            if (isIdle && !lockScreen.locked) {
                lockScreen.lock();
            }
        }
    }

    IdleMonitor {
        id: idleScreenOffMonitor
        timeout: Math.max(30, SettingsData.lock?.idleScreenOffSeconds ?? 900)
        respectInhibitors: true
        onIsIdleChanged: {
            if (isIdle) {
                root.setMonitorsAwake(false);
            } else {
                root.setMonitorsAwake(true);
            }
        }
    }

    // While already locked, ignore app idle inhibitors so a background
    // browser/video tab behind the lock screen can't keep the display awake.
    IdleMonitor {
        id: lockedScreenOffMonitor
        timeout: Math.max(30, SettingsData.lock?.idleScreenOffSeconds ?? 900)
        respectInhibitors: false
        enabled: lockScreen.locked
        onIsIdleChanged: {
            if (isIdle && lockScreen.locked) {
                root.setMonitorsAwake(false);
            } else if (!isIdle) {
                root.setMonitorsAwake(true);
            }
        }
    }

    // IPC handlers: `qs -c dashq ipc call theme ...` / `qs -c dashq ipc call bar ...`
    IpcHandler {
        target: "theme"

        function setWallpaper(path: string): string {
            SessionData.setWallpaper(path);
            MatugenService.requestGenerate(path, SessionData.isLightMode);
            return "ok";
        }

        function toggleMode(): string {
            SessionData.toggleLightMode();
            return SessionData.isLightMode ? "light" : "dark";
        }

        function regenerate(): string {
            MatugenService.regenerate();
            return "ok";
        }
    }

    IpcHandler {
        target: "bar"

        function toggle(): string {
            SessionData.toggleBarVisible();
            return SessionData.barVisible ? "visible" : "hidden";
        }

        function setDensity(level: string): string {
            return SettingsData.setDensity(level) ? "ok" : "invalid";
        }

        function setFloating(enabled: bool): string {
            SettingsData.setFloating(enabled);
            return "ok";
        }
    }

    IpcHandler {
        target: "popup"

        function toggle(name: string): string {
            return PopupState.toggle(name) || "closed";
        }

        function close(): string {
            PopupState.close();
            return "closed";
        }
    }

    IpcHandler {
        target: "lock"

        function lock(): string {
            lockScreen.lock();
            return lockScreen.locked ? "locked" : "locking";
        }

        function status(): string {
            return lockScreen.locked ? "locked" : "unlocked";
        }
    }

    IpcHandler {
        target: "settings"

        function toggle(): string {
            root.toggleSettings();
            return settingsLoader.active ? "open" : "closed";
        }

        function open(): string {
            root.openSettings("");
            return "open";
        }

        function close(): string {
            root.closeSettings();
            return "closed";
        }

        function openPage(page: string): string {
            const key = String(page || "").trim().toLowerCase();
            if (root.validSettingsPages.indexOf(key) < 0)
                return "invalid";
            root.openSettings(key);
            return key;
        }
    }
}
