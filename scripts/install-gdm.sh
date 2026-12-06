#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
INSTALL_ROOT="${DESTDIR:-}"
SOURCE_RESOURCE="$ROOT_DIR/dist/GDM/Aura/gnome-shell-theme.gresource"
TARGET_RESOURCE='/usr/share/gnome-shell/theme/Aura/gnome-shell-theme.gresource'
STATE_FILE='/var/lib/gnome-aura-theme/gdm-theme.previous'
ALTERNATIVE_NAME='gdm-theme.gresource'
GDM_LINK='/usr/share/gnome-shell/gdm-theme.gresource'

if [[ $# -ne 0 ]]; then
    printf 'Usage: %s\n' "$0" >&2
    exit 2
fi

if [[ ! -f "$SOURCE_RESOURCE" ]]; then
    printf 'Error: GDM build output is missing. Run scripts/build.sh first.\n' >&2
    exit 1
fi

if ! command -v update-alternatives >/dev/null 2>&1; then
    printf 'Error: update-alternatives is required to install the GDM theme.\n' >&2
    exit 1
fi

if [[ -z "$INSTALL_ROOT" && $EUID -ne 0 ]]; then
    if ! command -v sudo >/dev/null 2>&1; then
        printf 'Error: run this script as root to install the GDM theme.\n' >&2
        exit 1
    fi
    exec sudo -- "$ROOT_DIR/scripts/install-gdm.sh"
fi

alternatives() {
    if [[ -n "$INSTALL_ROOT" ]]; then
        update-alternatives --root "$INSTALL_ROOT" "$@"
    else
        update-alternatives "$@"
    fi
}

previous_value=''
if alternatives --query "$ALTERNATIVE_NAME" >/dev/null 2>&1; then
    previous_value=$(alternatives --query "$ALTERNATIVE_NAME" | sed -n 's/^Value: //p')
fi

install -D -m 0644 "$SOURCE_RESOURCE" "$INSTALL_ROOT$TARGET_RESOURCE"
install -D -m 0644 "$ROOT_DIR/src/COPYRIGHT.Yaru" "$INSTALL_ROOT/usr/share/gnome-shell/theme/Aura/COPYRIGHT.Yaru"
install -D -m 0644 "$ROOT_DIR/src/COPYING.GPL-3.0" "$INSTALL_ROOT/usr/share/gnome-shell/theme/Aura/COPYING.GPL-3.0"
install -D -m 0644 "$ROOT_DIR/src/COPYING.LGPL-2.1" "$INSTALL_ROOT/usr/share/gnome-shell/theme/Aura/COPYING.LGPL-2.1"
install -D -m 0644 "$ROOT_DIR/src/COPYING.Aura" "$INSTALL_ROOT/usr/share/gnome-shell/theme/Aura/COPYING.Aura"
install -d -m 0755 "$INSTALL_ROOT$(dirname -- "$STATE_FILE")"
if [[ ! -f "$INSTALL_ROOT$STATE_FILE" ]]; then
    printf '%s\n' "$previous_value" > "$INSTALL_ROOT$STATE_FILE"
fi

alternatives --install "$GDM_LINK" "$ALTERNATIVE_NAME" "$TARGET_RESOURCE" 20
alternatives --set "$ALTERNATIVE_NAME" "$TARGET_RESOURCE"

printf 'Installed %s\n' "$INSTALL_ROOT$TARGET_RESOURCE"
if [[ -z "$INSTALL_ROOT" ]]; then
    printf 'Aura is selected for GDM. Restart GDM or reboot to load it; restarting GDM closes the graphical session.\n'
    printf 'Run scripts/uninstall-gdm.sh to restore the previous GDM theme.\n'
else
    printf 'Staged the GDM theme and alternatives selection under %s\n' "$INSTALL_ROOT"
fi
