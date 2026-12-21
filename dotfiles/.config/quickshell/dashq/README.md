# dashq

Quickshell configuration for `void-material`, containing the `dash-polkit` authentication agent styled after [Soteria](https://github.com/ImVaskel/soteria).

## Structure

- `shell.qml` — `dashq` root (`ShellRoot`)
- `dash-polkit/DashPolkit.qml` — `PolkitAgent` overlay dialog (`dash-polkit`)
- `dash-polkit/Theme.qml` — color, font, and layout tokens (easy to template with `matugen`)
- `dash-polkit/qmldir` — local QML module definition

## Running

Start `dashq` manually:

```sh
quickshell -c dashq
```

In MangoWC (`dotfiles/.config/mango/config.conf`), `exec_once=quickshell -c dashq` launches it on login.

## Testing

Trigger a real Polkit prompt:

```sh
pkexec true
```

To preview the dialog layout without invoking `pkexec`, temporarily set `preview: true` on `DashPolkit` in `shell.qml` and reload `dashq`.
