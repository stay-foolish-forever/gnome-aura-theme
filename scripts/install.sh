#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
THEMES_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/themes"
TARGET_DIR="$THEMES_DIR/Aura"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-4.0"
LIBADWAITA_TARGET="$CONFIG_DIR/gtk.css"
LIBADWAITA_ASSETS_TARGET="$CONFIG_DIR/aura-assets"

if [[ $# -gt 1 || ( $# -eq 1 && "$1" != '--libadwaita' ) ]]; then
    printf 'Usage: %s [--libadwaita]\n' "$0" >&2
    exit 2
fi

if [[ ! -f "$ROOT_DIR/dist/Aura/index.theme" ]]; then
    printf 'Error: build output is missing. Run scripts/build.sh first.\n' >&2
    exit 1
fi

if [[ $# -eq 1 && ! -f "$ROOT_DIR/dist/libadwaita/gtk.css" ]]; then
    printf 'Error: libadwaita build output is missing. Run scripts/build.sh first.\n' >&2
    exit 1
fi

"$ROOT_DIR/scripts/backup.sh"

rm -rf -- "$TARGET_DIR"
mkdir -p "$TARGET_DIR"
cp -a "$ROOT_DIR/dist/Aura/." "$TARGET_DIR/"
printf 'Installed %s\n' "$TARGET_DIR"

if [[ $# -eq 1 ]]; then
    mkdir -p "$CONFIG_DIR"
    cp -a "$ROOT_DIR/dist/libadwaita/gtk.css" "$LIBADWAITA_TARGET"
    rm -rf -- "$LIBADWAITA_ASSETS_TARGET"
    printf 'Installed %s\n' "$LIBADWAITA_TARGET"
fi

printf 'Run scripts/apply.sh to select Aura for GTK and GNOME Shell.\n'
printf 'Run scripts/rollback.sh to restore the pre-installation state.\n'
