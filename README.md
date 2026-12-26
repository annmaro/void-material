<a name="top"></a>
<p align="center">
  <img src="https://cdn.simpleicons.org/voidlinux/478061" alt="Void Linux Logo" width="102" height="102" />
</p>

<p align="center">
  <a href="https://github.com/mangowm/mango">
    <img src="https://img.shields.io/badge/WM-Mango-ff9e3b?style=for-the-badge&labelColor=363a4f&logo=wayland&logoColor=ff9e3b" alt="Mango" />
  </a>
  <a href="https://quickshell.outfoxxed.me">
    <img src="https://img.shields.io/badge/SHELL-DashQ-babbf1?style=for-the-badge&labelColor=363a4f&logo=materialdesign&logoColor=babbf1" alt="DashQ" />
  </a>
  <a href="https://voidlinux.org">
    <img src="https://img.shields.io/badge/VOID-ROLLING-81c8be?style=for-the-badge&labelColor=363a4f&logo=voidlinux&logoColor=81c8be" alt="Void Linux" />
  </a>
  <a href="https://github.com/zen-kernel/zen-kernel">
    <img src="https://img.shields.io/badge/KERNEL-ZEN-ef9f76?style=for-the-badge&labelColor=363a4f&logo=linux&logoColor=ef9f76" alt="Zen Kernel" />
  </a>
  <a href="./LICENSE.md">
    <img src="https://img.shields.io/badge/LICENSE-MIT-ef9f76?style=for-the-badge&labelColor=363a4f&logo=opensourceinitiative&logoColor=ef9f76" alt="License" />
  </a>
</p>

A Void Linux desktop configuration built around **runit**, the **Mango** Wayland compositor (**mangowm**), and **DashQ** (a Quickshell-based desktop shell) with end-to-end **Matugen dynamic theming**, custom **xbps-src** templates, **Btrfs/Snapper** rollbacks, and an optional custom **zen-kernel** build.

Ported from [nixri](https://github.com/annmaro/nixri) to keep dotfiles, system configs, custom package templates, kernel config, and bootstrap scripts cleanly organized and reproducible on Void Linux.

## Screenshots

<!-- Replace the empty src/href placeholders below with your screenshot URLs or relative paths -->

<p align="center">
  <a href="" target="_blank">
    <img src="" width="800" alt="Void Linux configuration preview 1" />
  </a>
</p>

<p align="center">
  <a href="" target="_blank">
    <img src="" width="800" alt="Void Linux configuration preview 2" />
  </a>
</p>

<details>
<summary>More screenshots</summary>

<p align="center">
  <a href="" target="_blank">
    <img src="" width="800" alt="Void Linux configuration preview 3" />
  </a>
</p>

<p align="center">
  <a href="" target="_blank">
    <img src="" width="800" alt="Void Linux configuration preview 4" />
  </a>
</p>

<p align="center">
  <a href="" target="_blank">
    <img src="" width="800" alt="Void Linux configuration preview 5" />
  </a>
</p>

<p align="center">
  <a href="" target="_blank">
    <img src="" width="800" alt="Void Linux configuration preview 6" />
  </a>
</p>

</details>

## Table of Contents

- [Features](#features)
- [Repository Structure](#repository-structure)
  - [Dynamic Theming](#dynamic-theming)
  - [Custom Packages & Kernel](#custom-packages--kernel)
  - [Mango Configuration](#mango-configuration)
  - [System & Services](#system--services)
- [Installation](#installation)
- [Secrets & Local State](#secrets--local-state)
- [Validation](#validation)
- [Rollbacks](#rollbacks)
- [Keybindings](#keybindings)
- [License](#license)
- [Credits](#credits)

## Features

- **Void Linux** (rolling release) with **runit** system and user services (`~/sv`).
- **Mango** (`mangowm`) Wayland compositor with layout switching (scroller, vertical scroller, tile, deck, monocle), blur, animations, and hot-corner overview.
- **DashQ** Quickshell desktop shell integration (bar widgets, weather, clock, music, controls, notifications, lock screen, and settings GUI).
- **Fuzzel** for application launching, logout menu (`fuzzel-logout`), and keybindings cheatsheet (`fuzzel-keybinds`).
- **Fnott** Wayland notification daemon paired with `dashq-notify-logger` for persistent notification history.
- **Waytrogen** wallpaper picker paired with **gSlapper** (video wallpapers) and **awww** (static wallpapers).
- Complete **Matugen Material You dynamic theming** across:
  - **GTK3 & GTK4** (Thunar, Libadwaita dialogs, dynamic **Papirus** folder accent color matching via `papirus-folders`).
  - **Qt6** via `qt6ct` and **Kvantum** Matugen themes.
  - **Mango**, **DashQ (Quickshell)**, **Fuzzel**, and **Fnott**.
  - **Terminal & CLI**: **Foot**, **Rovr**, and **Fastfetch**.
- Declarative package lists (`packages.txt` and `custom-packages.txt`) with custom **xbps-src** templates (`gslapper`, `waytrogen`).
- Optional custom **zen-kernel** build script and `.config`.
- **Snapper** + **grub-btrfs** snapshots for fast bootable rollbacks.
- **earlyoom** and **zramen** (zstd) memory management tuned out of the box.
- **libvirt / QEMU / virt-manager**, **Docker**, **WireGuard**, **Syncthing**, **Avahi/mDNS**, and **rclone** user services.

## Repository Structure

```text
.
├── install.sh
├── packages.txt
├── custom-packages.txt
├── LICENSE.md
├── README.md
├── dotfiles/
│   ├── .bashrc
│   ├── .bash_profile
│   ├── .bash_logout
│   ├── .inputrc
│   ├── .config/
│   │   ├── btop/
│   │   ├── fish/
│   │   ├── fnott/
│   │   ├── foot/
│   │   ├── fuzzel/
│   │   ├── git/
│   │   ├── gtk-3.0/
│   │   ├── gtk-4.0/
│   │   ├── mango/
│   │   ├── mimeapps.list
│   │   ├── mpv/
│   │   ├── nvim/
│   │   ├── papirus-folders/
│   │   ├── quickshell/
│   │   │   └── dashq/
│   │   ├── rovr/
│   │   ├── satty/
│   │   ├── Thunar/
│   │   ├── user-dirs.dirs
│   │   ├── user-dirs.locale
│   │   ├── waytrogen/
│   │   ├── xdg-desktop-portal/
│   │   ├── xfce4/
│   │   └── zed/
│   ├── .local/
│   │   └── bin/
│   │       ├── dashq
│   │       ├── dashq-notifications
│   │       ├── dashq-notify-logger
│   │       ├── fuzzel-keybinds
│   │       ├── fuzzel-logout
│   │       ├── mango-wallpaper
│   │       ├── nvim-scratchpad
│   │       ├── screen-record
│   │       ├── set-theme
│   │       ├── toggle-night-mode
│   │       └── waytrogen-hook
│   └── sv/
│       ├── rclone-gdrive-comics/
│       └── rclone-gdrive-passwords/
├── etc/
│   ├── avahi/
│   │   └── avahi-daemon.conf
│   ├── enabled-services.txt
│   ├── fstab
│   ├── hostname
│   ├── locale.conf
│   ├── nsswitch.conf
│   ├── rc.conf
│   ├── rc.local
│   ├── snapper-root
│   ├── ssh/
│   │   ├── ssh_config
│   │   └── sshd_config.d/
│   │       └── 99-custom.conf
│   ├── sv/
│   │   ├── earlyoom/
│   │   │   └── conf
│   │   └── zramen/
│   │       └── conf
│   ├── wireguard/
│   │   └── proton.conf.example
│   └── xbps.d/
│       └── 00-repository-main.conf
├── grub/
│   ├── 40_custom
│   ├── grub
│   └── grub-btrfs.config
├── kernel/
│   ├── .config
│   └── build-kernel.sh
└── srcpkgs/
    ├── gslapper/
    │   └── template
    └── waytrogen/
        └── template
```

### Dynamic Theming

Dynamic theming is powered by **Matugen** (`dotfiles/.config/quickshell/dashq/matugen/config.toml`) and orchestrated by `set-theme` and `waytrogen-hook` in `dotfiles/.local/bin/`:

- **Wallpaper & Color Extraction**: Picking a wallpaper in Waytrogen (`Mod + W`) or running `set-theme /path/to/file [dark|light]` applies video wallpapers via **gSlapper** (extracting a frame with `ffmpegthumbnailer` for Matugen) or static wallpapers via **awww**, then runs Matugen in `dark` or `light` mode using the selected scheme.
- **GTK3, GTK4 & Icons**: Updates `~/.config/gtk-3.0/colors.css` and `gtk-4.0/colors.css`, sets `gsettings` (`color-scheme`, `gtk-theme`, `icon-theme`, cursor theme), and matches **Papirus** folder icon colors to the closest Matugen primary hue via `papirus-folders`.
- **Qt6 & Kvantum**: Regenerates `~/.config/qt6ct/colors/matugen.conf` and `~/.config/Kvantum/matugen/matugen.{kvconfig,svg}`.
- **Compositor & Shell**: Updates DashQ (`~/.cache/dashq/colors.json`), Mango (`~/.config/mango/colors.conf` + `mmsg dispatch reload_config`), Foot, Fuzzel, and restarts Fnott to apply updated notification styling.
- **CLI & Tools**: Regenerates themes for Rovr and Fastfetch.

### Custom Packages & Kernel

- **`srcpkgs/`**: Custom `xbps-src` templates hard-linked into `~/src/void-packages/srcpkgs/` and installed from `hostdir/binpkgs`:
  - `gslapper` — Wayland video wallpaper utility (modern `mpvpaper` replacement)
  - `waytrogen` — GUI wallpaper changer for Wayland
  - `awww` — built from the official `void-packages` template when present
- **`kernel/`**: Optional custom **zen-kernel** configuration (`.config`) and build script (`build-kernel.sh`). It builds, installs modules and kernel image, regenerates initramfs with `dracut`, and updates `/boot/grub/grub.cfg`.

### Mango Configuration

Mango (`mangowm`) is configured in:

```text
dotfiles/.config/mango/config.conf
```

It handles autostart (`pipewire`, `foot --server`, `fnott`, `dashq`, `mango-wallpaper`, `wlsunset`, `cliphist`, `runsvdir ~/sv`, `gnome-keyring-daemon`, `mpd`, `mpDris2`), blur and animation curves, scroller/tag rules, monitor layouts (`DP-1` and `eDP-1`), window opacity/proportion rules, and sources `~/.config/mango/colors.conf` dynamically.

### System & Services

- `etc/enabled-services.txt` lists all runit services linked into `/var/service/` (`avahi-daemon`, `chronyd`, `cronie`, `dbus`, `dhcpcd`, `docker`, `earlyoom`, `greetd`, `grub-btrfs`, `iwd`, `libvirtd`, `polkitd`, `sshd`, `udevd`, `virtlockd`, `virtlogd`, `zramen`, and tty gettys).
- `etc/sv/earlyoom/conf` avoids killing `init`, `runit`, `Xorg`, `mango`, `sway`, `sshd`, and `dbus-daemon`.
- `etc/sv/zramen/conf` configures `zstd` compressed swap in RAM.
- `etc/snapper-root` configures Btrfs root snapshots for `grub-btrfs` integration.
- `grub/` provides `grub`, `grub-btrfs.config`, and `40_custom`.

<p align="right">
  <a href="#top">
    <img src="https://img.shields.io/badge/↑_Back_to_Top-363a4f?style=flat-square" alt="Back to top" />
  </a>
</p>

## Installation

This configuration assumes a fresh Void Linux installation (with `git` and `sudo` configured for your regular user).

### 1. Clone the repository

```sh
git clone https://github.com/annmaro/void-material.git ~/void-material
cd ~/void-material
```

### 2. Review hardware-specific files

Before running the installer, review and adjust if needed:

- `dotfiles/.config/mango/config.conf` (monitor rules for `DP-1` / `eDP-1`)
- `etc/hostname` and `etc/locale.conf`
- `etc/snapper-root` (`ALLOW_USERS`)
- `etc/fstab` (for reference only — `install.sh` never overwrites `/etc/fstab`)

### 3. Run the bootstrap script

Run all standard steps (packages, custom `xbps-src` packages, dotfiles symlinks, `/etc` configs, GRUB, and runit services):

```sh
./install.sh
```

Preview actions first without changing anything:

```sh
./install.sh --dry-run
```

Or run individual steps:

| Flag         | Action                                                                 |
| ------------ | ---------------------------------------------------------------------- |
| `--all`      | Run all standard steps (default; excludes `--kernel`)                  |
| `--packages` | Configure mirror and install packages from `packages.txt`              |
| `--custom`   | Clone/bootstrap `void-packages`, build & install custom `srcpkgs/` + `awww` |
| `--dotfiles` | Symlink `dotfiles/` into `$HOME` (backs up existing non-symlink files) |
| `--etc`      | Deploy safe configs from `etc/` (explicitly skips `/etc/fstab`)        |
| `--grub`     | Deploy `grub/` configs and regenerate `/boot/grub/grub.cfg`            |
| `--services` | Enable runit services listed in `etc/enabled-services.txt`             |
| `--kernel`   | Build & install custom `zen-kernel` via `kernel/build-kernel.sh`       |
| `--copy`     | Copy dotfiles instead of symlinking                                    |
| `--dry-run`  | Print commands without modifying the system                            |

### 4. Build the custom zen-kernel (optional)

```sh
git clone -b 7.3/main https://github.com/zen-kernel/zen-kernel.git ~/src/zen-kernel
./install.sh --kernel
```

### 5. Post-install steps

- Uncomment your locale (e.g. `en_US.UTF-8 UTF-8`) in `/etc/default/libc-locales` and run:
  ```sh
  sudo xbps-reconfigure -f glibc-locales
  ```
- Apply your first wallpaper and generate Matugen color schemes:
  ```sh
  set-theme /path/to/wallpaper.png dark
  ```
- Reboot into your new Void + Mango + DashQ session via `greetd` / `tuigreet`.

<p align="right">
  <a href="#top">
    <img src="https://img.shields.io/badge/↑_Back_to_Top-363a4f?style=flat-square" alt="Back to top" />
  </a>
</p>

## Secrets & Local State

Plaintext secrets and machine-local state are excluded via `.gitignore`:

- `dotfiles/.config/git/local.age` (encrypted Git local config; decrypt to `dotfiles/.config/git/local`)
- `dotfiles/.config/age/keys.txt`
- `dotfiles/.config/rclone/rclone.conf`
- `etc/wireguard/proton.conf.example` (template only — fill and copy manually to `/etc/wireguard/`)

Never commit private keys (`*.key`, `*.pem`), `.env`, or decrypted credentials.

## Validation

Check installer script syntax:

```sh
sh -n install.sh
```

Verify installed XBPS packages and running runit services:

```sh
sudo xbps-pkgdb -a
sudo sv status /var/service/*
```

## Rollbacks

Snapshots are managed with **Snapper** (`etc/snapper-root`) and exposed in the boot menu by **grub-btrfs**:

List root snapshots:

```sh
sudo snapper -c root list
```

Create a manual snapshot before major changes:

```sh
sudo snapper -c root create -d "pre-update"
```

Reboot and select an earlier snapshot from the GRUB **Void Linux snapshots** submenu if needed.

## Keybindings

Mango keybindings are maintained in `dotfiles/.config/mango/config.conf`, with a searchable cheatsheet in:

```text
dotfiles/.config/fuzzel/keybinds.txt
```

Press `Mod + Ctrl + K` to open the `fuzzel-keybinds` cheatsheet viewer.

## License

This project is licensed under the MIT License. See the [LICENSE.md](./LICENSE.md) file for details.

## Credits

| Credit                                                  | Reason                                                                                             |
| ------------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| [nixri](https://github.com/annmaro/nixri)               | Original NixOS configuration, Mango layout, DashQ shell, and README structure                      |
| [BW20-dots](https://codeberg.org/BW20/dots)             | Matugen & dynamic theming architecture (GTK CSS live reload, QtCT palette, and wallpaper workflow) |
| [mangowm/mango](https://github.com/mangowm/mango)       | Wayland compositor                                                                                 |
| [Quickshell](https://quickshell.outfoxxed.me)           | Desktop shell framework powering DashQ                                                             |
| [Void Linux](https://voidlinux.org)                     | Operating system, XBPS, and runit                                                                  |

<p align="right">
  <a href="#top">
    <img src="https://img.shields.io/badge/↑_Back_to_Top-363a4f?style=flat-square" alt="Back to top" />
  </a>
</p>
