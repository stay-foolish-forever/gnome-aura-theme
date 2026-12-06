#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
INSTALL_ROOT="${DESTDIR:-}"
TARGET_DIR='/usr/share/gnome-shell/theme/Aura'
TARGET_RESOURCE="$TARGET_DIR/gnome-shell-theme.gresource"
STATE_FILE='/var/lib/gnome-aura-theme/gdm-theme.previous'
ALTERNATIVE_NAME='gdm-theme.gresource'

if [[ $# -ne 0 ]]; then
    printf 'Usage: %s\n' "$0" >&2
    exit 2
fi

if ! command -v update-alternatives >/dev/null 2>&1; then
    printf 'Error: update-alternatives is required to remove the GDM theme.\n' >&2
    exit 1
fi

if [[ -z "$INSTALL_ROOT" && $EUID -ne 0 ]]; then
    if ! command -v sudo >/dev/null 2>&1; then
        printf 'Error: run this script as root to remove the GDM theme.\n' >&2
        exit 1
    fi
    exec sudo -- "$ROOT_DIR/scripts/uninstall-gdm.sh"
fi

alternatives() {
    if [[ -n "$INSTALL_ROOT" ]]; then
        update-alternatives --root "$INSTALL_ROOT" "$@"
    else
        update-alternatives "$@"
    fi
}

previous_value=''
if [[ -f "$INSTALL_ROOT$STATE_FILE" ]]; then
    IFS= read -r previous_value < "$INSTALL_ROOT$STATE_FILE" || true
fi

if alternatives --query "$ALTERNATIVE_NAME" >/dev/null 2>&1 \
    && alternatives --list "$ALTERNATIVE_NAME" | grep -Fxq "$TARGET_RESOURCE"; then
    alternatives --remove "$ALTERNATIVE_NAME" "$TARGET_RESOURCE"
fi

if [[ -n "$previous_value" ]]; then
    if alternatives --query "$ALTERNATIVE_NAME" >/dev/null 2>&1 \
        && alternatives --list "$ALTERNATIVE_NAME" | grep -Fxq "$previous_value"; then
        alternatives --set "$ALTERNATIVE_NAME" "$previous_value"
    else
        printf 'Warning: the previous GDM theme is no longer registered: %s\n' "$previous_value" >&2
    fi
fi

rm -rf -- "$INSTALL_ROOT$TARGET_DIR"
rm -f -- "$INSTALL_ROOT$STATE_FILE"
rmdir "$INSTALL_ROOT$(dirname -- "$STATE_FILE")" 2>/dev/null || true

printf 'Removed %s\n' "$INSTALL_ROOT$TARGET_DIR"
if [[ -z "$INSTALL_ROOT" ]]; then
    printf 'Restored the previous GDM theme selection. Restart GDM or reboot to load it; restarting GDM closes the graphical session.\n'
else
    printf 'Restored the staged GDM alternatives selection under %s\n' "$INSTALL_ROOT"
fi
