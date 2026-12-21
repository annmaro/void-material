#!/bin/sh
# Script to compile & install custom zen-kernel on Void Linux
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
KERNEL_SRC="${KERNEL_SRC:-$HOME/src/zen-kernel}"
CONFIG_FILE="$SCRIPT_DIR/.config"
JOBS="${JOBS:-$(nproc)}"

if [ ! -d "$KERNEL_SRC" ]; then
    echo "Kernel source not found at: $KERNEL_SRC" >&2
    echo "Clone it with: git clone -b 7.3/main https://github.com/zen-kernel/zen-kernel.git \"$KERNEL_SRC\"" >&2
    exit 1
fi

cp "$CONFIG_FILE" "$KERNEL_SRC/.config"
cd "$KERNEL_SRC"
make olddefconfig
make -j"$JOBS"
sudo make modules_install
sudo make install
sudo dracut --force --kver "$(make -s kernelrelease)"
sudo grub-mkconfig -o /boot/grub/grub.cfg
