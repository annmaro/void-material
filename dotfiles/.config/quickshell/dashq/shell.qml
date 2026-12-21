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
import "./dash-polkit" as Polkit

ShellRoot {
    id: root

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

    // Idle timers: 10 min lock (600s), 15 min screen off (900s)
    IdleMonitor {
        id: idleLockMonitor
        timeout: 600
        respectInhibitors: true
        onIsIdleChanged: {
            if (isIdle && !lockScreen.locked) {
                lockScreen.lock();
            }
        }
    }

    IdleMonitor {
        id: idleScreenOffMonitor
        timeout: 900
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
        timeout: 900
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
}
