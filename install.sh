#!/bin/sh
# Main bootstrap / post-install script for void-material (Void Linux + Mango + DashQ)
set -eu

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
XBPS_SRC_DIR="${XBPS_SRC_DIR:-$HOME/src/void-packages}"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

DRY_RUN=0
USE_COPY=0
RUN_ALL=1

DO_PACKAGES=0
DO_CUSTOM=0
DO_DOTFILES=0
DO_ETC=0
DO_GRUB=0
DO_SERVICES=0
DO_KERNEL=0

log() {
    printf '\033[1;34m==>\033[0m %s\n' "$*"
}

warn() {
    printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2
}

err() {
    printf '\033[1;31m[err]\033[0m %s\n' "$*" >&2
}

run_cmd() {
    if [ "$DRY_RUN" -eq 1 ]; then
        printf '[dry-run] %s\n' "$*"
        return 0
    fi
    "$@"
}

usage() {
    cat <<'EOF'
Usage: ./install.sh [options]

Without step flags, runs all standard steps:
  packages, custom-packages, dotfiles, etc, grub, services
  (kernel build is opt-in via --kernel)

Options:
  --all           Run all standard steps (default)
  --packages      Install XBPS packages from packages.txt
  --custom        Build & install xbps-src packages from custom-packages.txt (plus awww)
  --dotfiles      Link (or --copy) dotfiles/ into $HOME
  --etc           Deploy safe system configs from etc/ (skips /etc/fstab)
  --grub          Deploy GRUB configs from grub/ and run grub-mkconfig
  --services      Enable runit services listed in etc/enabled-services.txt
  --kernel        Build & install custom zen-kernel via kernel/build-kernel.sh
  --copy          Copy dotfiles instead of symlinking
  --dry-run       Print actions without making changes
  -h, --help      Show this help message

Environment variables:
  XBPS_SRC_DIR    Path to void-packages clone (default: ~/src/void-packages)
  KERNEL_SRC      Path to zen-kernel source (default: ~/src/zen-kernel)
  JOBS            Parallel jobs for kernel build (default: $(nproc))
EOF
}

if [ "$(id -u)" -eq 0 ]; then
    err "Do not run this script as root. Run it as your regular user; sudo will be used where needed."
    exit 1
fi

while [ $# -gt 0 ]; do
    case "$1" in
        --all)
            RUN_ALL=1
            ;;
        --packages)
            RUN_ALL=0
            DO_PACKAGES=1
            ;;
        --custom)
            RUN_ALL=0
            DO_CUSTOM=1
            ;;
        --dotfiles)
            RUN_ALL=0
            DO_DOTFILES=1
            ;;
        --etc)
            RUN_ALL=0
            DO_ETC=1
            ;;
        --grub)
            RUN_ALL=0
            DO_GRUB=1
            ;;
        --services)
            RUN_ALL=0
            DO_SERVICES=1
            ;;
        --kernel)
            RUN_ALL=0
            DO_KERNEL=1
            ;;
        --copy)
            USE_COPY=1
            ;;
        --dry-run)
            DRY_RUN=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            err "Unknown option: $1"
            usage >&2
            exit 1
            ;;
    esac
    shift
done

if [ "$RUN_ALL" -eq 1 ]; then
    DO_PACKAGES=1
    DO_CUSTOM=1
    DO_DOTFILES=1
    DO_ETC=1
    DO_GRUB=1
    DO_SERVICES=1
fi

backup_if_exists() {
    target="$1"
    use_sudo="${2:-0}"
    if [ -e "$target" ] || [ -L "$target" ]; then
        if [ -L "$target" ]; then
            return 0
        fi
        backup="${target}.bak.${TIMESTAMP}"
        warn "Backing up $target -> $backup"
        if [ "$use_sudo" -eq 1 ]; then
            run_cmd sudo cp -a "$target" "$backup"
        else
            run_cmd cp -a "$target" "$backup"
        fi
    fi
}

install_packages() {
    log "Installing XBPS packages from packages.txt..."
    if [ ! -f "$REPO_DIR/packages.txt" ]; then
        warn "packages.txt not found, skipping."
        return 0
    fi

    # Configure main repository mirror before syncing if present
    if [ -f "$REPO_DIR/etc/xbps.d/00-repository-main.conf" ]; then
        run_cmd sudo mkdir -p /etc/xbps.d
        run_cmd sudo install -m 644 "$REPO_DIR/etc/xbps.d/00-repository-main.conf" /etc/xbps.d/00-repository-main.conf
    fi

    # Ensure void-repo-nonfree is installed & synced first if listed
    if grep -qx 'void-repo-nonfree' "$REPO_DIR/packages.txt"; then
        run_cmd sudo xbps-install -Sy void-repo-nonfree || true
    fi

    run_cmd sudo xbps-install -Suy || true

    # Filter comments and blank lines; install in one batch
    pkgs="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_DIR/packages.txt" | tr '\n' ' ')"
    if [ -n "$pkgs" ]; then
        if [ "$DRY_RUN" -eq 1 ]; then
            printf '[dry-run] sudo xbps-install -y %s\n' "$pkgs"
        else
            # shellcheck disable=SC2086
            sudo xbps-install -y $pkgs
        fi
    fi
}

install_custom_packages() {
    log "Building & installing custom xbps-src packages..."
    if [ ! -d "$XBPS_SRC_DIR" ]; then
        log "Cloning void-packages into $XBPS_SRC_DIR..."
        run_cmd mkdir -p "$(dirname "$XBPS_SRC_DIR")"
        run_cmd git clone --depth 1 https://github.com/void-linux/void-packages.git "$XBPS_SRC_DIR"
    fi

    if [ ! -d "$XBPS_SRC_DIR/masterdir" ] && [ -x "$XBPS_SRC_DIR/xbps-src" ]; then
        log "Bootstrapping xbps-src binary-bootstrap..."
        run_cmd "$XBPS_SRC_DIR/xbps-src" binary-bootstrap
    fi

    # Link custom templates from srcpkgs/ into void-packages/srcpkgs/
    if [ -d "$REPO_DIR/srcpkgs" ]; then
        for pkg_dir in "$REPO_DIR/srcpkgs"/*; do
            [ -d "$pkg_dir" ] || continue
            pkg_name="$(basename "$pkg_dir")"
            dest="$XBPS_SRC_DIR/srcpkgs/$pkg_name"
            log "Syncing custom template: $pkg_name"
            run_cmd rm -rf "$dest"
            run_cmd cp -al "$pkg_dir" "$dest" 2>/dev/null || run_cmd cp -a "$pkg_dir" "$dest"
        done
    fi

    build_list=""
    if [ -f "$REPO_DIR/custom-packages.txt" ]; then
        build_list="$(grep -vE '^[[:space:]]*(#|$)' "$REPO_DIR/custom-packages.txt" | tr '\n' ' ')"
    fi

    # Include official awww template if available in void-packages
    if [ -d "$XBPS_SRC_DIR/srcpkgs/awww" ]; then
        build_list="${build_list} awww"
    fi

    if [ -z "$build_list" ]; then
        warn "No custom packages to build."
        return 0
    fi

    for pkg in $build_list; do
        log "Building $pkg with xbps-src..."
        if [ "$DRY_RUN" -eq 1 ]; then
            printf '[dry-run] (cd %s && ./xbps-src pkg %s)\n' "$XBPS_SRC_DIR" "$pkg"
            printf '[dry-run] sudo xbps-install -y --repository=%s/hostdir/binpkgs %s\n' "$XBPS_SRC_DIR" "$pkg"
        else
            (cd "$XBPS_SRC_DIR" && ./xbps-src pkg "$pkg")
            sudo xbps-install -y --repository="$XBPS_SRC_DIR/hostdir/binpkgs" "$pkg"
        fi
    done
}

deploy_dotfile() {
    src="$1"
    dest="$2"
    if [ "$USE_COPY" -eq 1 ]; then
        backup_if_exists "$dest" 0
        run_cmd mkdir -p "$(dirname "$dest")"
        run_cmd cp -a "$src" "$dest"
    else
        if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
            return 0
        fi
        backup_if_exists "$dest" 0
        run_cmd rm -rf "$dest"
        run_cmd mkdir -p "$(dirname "$dest")"
        run_cmd ln -s "$src" "$dest"
    fi
}

install_dotfiles() {
    log "Deploying dotfiles to $HOME (mode: $( [ "$USE_COPY" -eq 1 ] && echo copy || echo symlink ))..."
    DOTS="$REPO_DIR/dotfiles"
    if [ ! -d "$DOTS" ]; then
        warn "dotfiles/ directory not found, skipping."
        return 0
    fi

    # Top-level shell dotfiles
    for f in .bashrc .bash_profile .bash_logout .inputrc; do
        if [ -f "$DOTS/$f" ]; then
            deploy_dotfile "$DOTS/$f" "$HOME/$f"
        fi
    done

    # ~/.config/* entries
    if [ -d "$DOTS/.config" ]; then
        run_cmd mkdir -p "$HOME/.config"
        for entry in "$DOTS/.config"/*; do
            [ -e "$entry" ] || continue
            name="$(basename "$entry")"
            deploy_dotfile "$entry" "$HOME/.config/$name"
        done
    fi

    # ~/.local/bin/* scripts
    if [ -d "$DOTS/.local/bin" ]; then
        run_cmd mkdir -p "$HOME/.local/bin"
        for script in "$DOTS/.local/bin"/*; do
            [ -e "$script" ] || continue
            name="$(basename "$script")"
            run_cmd chmod +x "$script"
            deploy_dotfile "$script" "$HOME/.local/bin/$name"
        done
    fi

    # ~/.local/share/qutebrowser/greasemonkey/* userscripts
    if [ -d "$DOTS/.local/share/qutebrowser/greasemonkey" ]; then
        run_cmd mkdir -p "$HOME/.local/share/qutebrowser/greasemonkey"
        for script in "$DOTS/.local/share/qutebrowser/greasemonkey"/*; do
            [ -e "$script" ] || continue
            name="$(basename "$script")"
            deploy_dotfile "$script" "$HOME/.local/share/qutebrowser/greasemonkey/$name"
        done
    fi

    # ~/sv/* user runit services
    if [ -d "$DOTS/sv" ]; then
        run_cmd mkdir -p "$HOME/sv"
        for svc in "$DOTS/sv"/*; do
            [ -d "$svc" ] || continue
            name="$(basename "$svc")"
            for hook in run finish; do
                [ -f "$svc/$hook" ] && run_cmd chmod +x "$svc/$hook"
            done
            deploy_dotfile "$svc" "$HOME/sv/$name"
        done
    fi

    if command -v xdg-user-dirs-update >/dev/null 2>&1; then
        run_cmd xdg-user-dirs-update || true
    fi
}

install_etc_file() {
    src="$1"
    dest="$2"
    mode="$3"
    if [ ! -f "$src" ]; then
        return 0
    fi
    run_cmd sudo mkdir -p "$(dirname "$dest")"
    backup_if_exists "$dest" 1
    run_cmd sudo install -m "$mode" "$src" "$dest"
}

install_etc() {
    log "Deploying system configuration files from etc/..."
    ETC="$REPO_DIR/etc"
    if [ ! -d "$ETC" ]; then
        warn "etc/ directory not found, skipping."
        return 0
    fi

    install_etc_file "$ETC/xbps.d/00-repository-main.conf" /etc/xbps.d/00-repository-main.conf 644
    install_etc_file "$ETC/hostname" /etc/hostname 644
    install_etc_file "$ETC/locale.conf" /etc/locale.conf 644
    install_etc_file "$ETC/rc.conf" /etc/rc.conf 644
    install_etc_file "$ETC/rc.local" /etc/rc.local 755
    install_etc_file "$ETC/nsswitch.conf" /etc/nsswitch.conf 644
    install_etc_file "$ETC/avahi/avahi-daemon.conf" /etc/avahi/avahi-daemon.conf 644
    install_etc_file "$ETC/ssh/ssh_config" /etc/ssh/ssh_config 644
    install_etc_file "$ETC/ssh/sshd_config.d/99-custom.conf" /etc/ssh/sshd_config.d/99-custom.conf 644
    install_etc_file "$ETC/sv/earlyoom/conf" /etc/sv/earlyoom/conf 644
    install_etc_file "$ETC/sv/zramen/conf" /etc/sv/zramen/conf 644
    install_etc_file "$ETC/snapper-root" /etc/snapper/configs/root 644

    # Ensure root locale is generated if locale.conf was copied
    if [ -f "$ETC/locale.conf" ] && command -v xbps-reconfigure >/dev/null 2>&1; then
        warn "Remember to uncomment en_US.UTF-8 in /etc/default/libc-locales and run: sudo xbps-reconfigure -f glibc-locales"
    fi

    if [ -f "$ETC/fstab" ]; then
        warn "Skipping /etc/fstab (hardware/UUID specific). Compare manually against: $ETC/fstab"
    fi
    if [ -f "$ETC/wireguard/proton.conf.example" ]; then
        warn "WireGuard example found at $ETC/wireguard/proton.conf.example (copy & fill manually into /etc/wireguard/)"
    fi
}

install_grub() {
    log "Deploying GRUB configuration from grub/..."
    GRUB_DIR="$REPO_DIR/grub"
    if [ ! -d "$GRUB_DIR" ]; then
        warn "grub/ directory not found, skipping."
        return 0
    fi

    install_etc_file "$GRUB_DIR/grub" /etc/default/grub 644
    install_etc_file "$GRUB_DIR/grub-btrfs.config" /etc/default/grub-btrfs/config 644
    install_etc_file "$GRUB_DIR/40_custom" /etc/grub.d/40_custom 755

    if command -v grub-mkconfig >/dev/null 2>&1; then
        log "Regenerating /boot/grub/grub.cfg..."
        run_cmd sudo grub-mkconfig -o /boot/grub/grub.cfg
    else
        warn "grub-mkconfig not found; skipping GRUB config regeneration."
    fi
}

enable_services() {
    log "Enabling runit services from etc/enabled-services.txt..."
    SVC_LIST="$REPO_DIR/etc/enabled-services.txt"
    if [ ! -f "$SVC_LIST" ]; then
        warn "etc/enabled-services.txt not found, skipping."
        return 0
    fi

    while IFS= read -r svc || [ -n "$svc" ]; do
        case "$svc" in
            ""|\#*) continue ;;
        esac
        if [ -d "/etc/sv/$svc" ]; then
            if [ ! -e "/var/service/$svc" ]; then
                log "Enabling service: $svc"
                run_cmd sudo ln -s "/etc/sv/$svc" "/var/service/$svc"
            fi
        else
            warn "Service directory /etc/sv/$svc not found, skipping."
        fi
    done < "$SVC_LIST"
}

build_kernel() {
    log "Building and installing custom zen-kernel..."
    if [ ! -x "$REPO_DIR/kernel/build-kernel.sh" ]; then
        err "kernel/build-kernel.sh not found or not executable."
        exit 1
    fi
    if [ "$DRY_RUN" -eq 1 ]; then
        printf '[dry-run] %s/kernel/build-kernel.sh\n' "$REPO_DIR"
    else
        "$REPO_DIR/kernel/build-kernel.sh"
    fi
}

[ "$DO_PACKAGES" -eq 1 ] && install_packages
[ "$DO_CUSTOM" -eq 1 ] && install_custom_packages
[ "$DO_DOTFILES" -eq 1 ] && install_dotfiles
[ "$DO_ETC" -eq 1 ] && install_etc
[ "$DO_GRUB" -eq 1 ] && install_grub
[ "$DO_SERVICES" -eq 1 ] && enable_services
[ "$DO_KERNEL" -eq 1 ] && build_kernel

log "Done!"
if [ "$DO_KERNEL" -eq 0 ]; then
    log "To build the custom zen-kernel later, run: ./install.sh --kernel"
fi
if [ "$DO_DOTFILES" -eq 1 ]; then
    log "Tip: Set a wallpaper and generate Matugen themes with: set-theme /path/to/wallpaper"
fi
