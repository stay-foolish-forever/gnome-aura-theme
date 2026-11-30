#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TARGET_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/themes/Aura"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-4.0"
LIBADWAITA_TARGET="$CONFIG_DIR/gtk.css"
LIBADWAITA_ASSETS_TARGET="$CONFIG_DIR/aura-assets"

if [[ $# -gt 1 || ( $# -eq 1 && "$1" != '--libadwaita' ) ]]; then
    printf 'Usage: %s [--libadwaita]\n' "$0" >&2
    exit 2
fi

rm -rf -- "$TARGET_DIR"
printf 'Removed %s\n' "$TARGET_DIR"

if [[ $# -eq 1 && -f "$LIBADWAITA_TARGET" ]]; then
    if [[ -f "$ROOT_DIR/dist/libadwaita/gtk.css" ]] && cmp -s "$ROOT_DIR/dist/libadwaita/gtk.css" "$LIBADWAITA_TARGET"; then
        rm -- "$LIBADWAITA_TARGET"
        rm -rf -- "$LIBADWAITA_ASSETS_TARGET"
        printf 'Removed %s\n' "$LIBADWAITA_TARGET"
    else
        printf 'Skipped modified or unverified %s\n' "$LIBADWAITA_TARGET" >&2
    fi
fi

printf 'Reset GTK and Shell theme selections in GNOME if Aura is still selected.\n'
printf 'Use scripts/rollback.sh instead to restore the complete pre-installation state.\n'
