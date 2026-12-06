#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
THEMES_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/themes"
TARGET_DIR="$THEMES_DIR/Aura"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-4.0"
LIBADWAITA_TARGET="$CONFIG_DIR/gtk.css"
LIBADWAITA_ASSETS_TARGET="$CONFIG_DIR/aura-assets"
KVANTUM_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/Kvantum"
KVANTUM_TARGET="$KVANTUM_DIR/Aura"
ICON_THEME_TARGET="${XDG_DATA_HOME:-$HOME/.local/share}/icons/Aura-Icons"
DECORATION_PLUGIN_DIR="${AURA_QT_PLUGIN_DIR:-$HOME/.local/lib/qt6/plugins}/wayland-decoration-client"
DECORATION_PLUGIN_TARGET="$DECORATION_PLUGIN_DIR/libaura.so"
DECORATION_NOTICE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/doc/QAuraDecorations"
with_libadwaita=0
with_kvantum=0
with_icons=0

for arg in "$@"; do
    case "$arg" in
        --libadwaita) with_libadwaita=1 ;;
        --kvantum) with_kvantum=1 ;;
        --icons) with_icons=1 ;;
        *)
            printf 'Usage: %s [--libadwaita] [--kvantum] [--icons]\n' "$0" >&2
            exit 2
            ;;
    esac
done

if [[ ! -f "$ROOT_DIR/dist/Aura/index.theme" ]]; then
    printf 'Error: build output is missing. Run scripts/build.sh first.\n' >&2
    exit 1
fi

if [[ "$with_libadwaita" == '1' && ! -f "$ROOT_DIR/dist/libadwaita/gtk.css" ]]; then
    printf 'Error: libadwaita build output is missing. Run scripts/build.sh first.\n' >&2
    exit 1
fi

if [[ "$with_kvantum" == '1' && ( ! -f "$ROOT_DIR/dist/Kvantum/Aura/Aura.kvconfig" || ! -f "$ROOT_DIR/dist/Kvantum/Aura/Aura.svg" ) ]]; then
    printf 'Error: Kvantum build output is missing. Run scripts/build.sh first.\n' >&2
    exit 1
fi

if [[ "$with_kvantum" == '1' && ! -f "$ROOT_DIR/dist/QAuraDecorations/wayland-decoration-client/libaura.so" ]]; then
    printf 'Error: Aura Wayland decoration build output is missing. Run scripts/build-decorations.sh first.\n' >&2
    exit 1
fi

if [[ "$with_kvantum" == '1' && ( ! -f "$ROOT_DIR/dist/QAuraDecorations/COPYRIGHT.QAuraDecorations" \
    || ! -f "$ROOT_DIR/dist/QAuraDecorations/COPYING.QAuraDecorations" \
    || ! -f "$ROOT_DIR/dist/QAuraDecorations/COPYING.GPL-3.0" \
    || ! -f "$ROOT_DIR/dist/QAuraDecorations/COPYING.Aura" ) ]]; then
    printf 'Error: Aura Wayland decoration license notices are missing. Run scripts/build-decorations.sh first.\n' >&2
    exit 1
fi

if [[ "$with_icons" == '1' && ! -f "$ROOT_DIR/dist/icons/Aura-Icons/index.theme" ]]; then
    printf 'Error: Aura-Icons build output is missing. Run scripts/build.sh first.\n' >&2
    exit 1
fi

"$ROOT_DIR/scripts/backup.sh"

rm -rf -- "$TARGET_DIR"
mkdir -p "$TARGET_DIR"
cp -a "$ROOT_DIR/dist/Aura/." "$TARGET_DIR/"
printf 'Installed %s\n' "$TARGET_DIR"

if [[ "$with_libadwaita" == '1' ]]; then
    mkdir -p "$CONFIG_DIR"
    cp -a "$ROOT_DIR/dist/libadwaita/gtk.css" "$LIBADWAITA_TARGET"
    rm -rf -- "$LIBADWAITA_ASSETS_TARGET"
    printf 'Installed %s\n' "$LIBADWAITA_TARGET"
fi

if [[ "$with_kvantum" == '1' ]]; then
    rm -rf -- "$KVANTUM_TARGET"
    mkdir -p "$KVANTUM_TARGET"
    cp -a "$ROOT_DIR/dist/Kvantum/Aura/." "$KVANTUM_TARGET/"
    printf 'Installed %s\n' "$KVANTUM_TARGET"

    mkdir -p "$DECORATION_PLUGIN_DIR"
    cp -a "$ROOT_DIR/dist/QAuraDecorations/wayland-decoration-client/libaura.so" "$DECORATION_PLUGIN_TARGET"
    printf 'Installed %s\n' "$DECORATION_PLUGIN_TARGET"

    rm -rf -- "$DECORATION_NOTICE_DIR"
    mkdir -p "$DECORATION_NOTICE_DIR"
    cp -a "$ROOT_DIR/dist/QAuraDecorations/COPYRIGHT.QAuraDecorations" \
        "$ROOT_DIR/dist/QAuraDecorations/COPYING.QAuraDecorations" \
        "$ROOT_DIR/dist/QAuraDecorations/COPYING.GPL-3.0" \
        "$ROOT_DIR/dist/QAuraDecorations/COPYING.Aura" \
        "$DECORATION_NOTICE_DIR/"
    printf 'Installed %s\n' "$DECORATION_NOTICE_DIR"
fi

if [[ "$with_icons" == '1' ]]; then
    rm -rf -- "$ICON_THEME_TARGET"
    mkdir -p "$ICON_THEME_TARGET"
    cp -a "$ROOT_DIR/dist/icons/Aura-Icons/." "$ICON_THEME_TARGET/"
    printf 'Installed %s\n' "$ICON_THEME_TARGET"
fi

apply_args=()
if [[ "$with_kvantum" == '1' ]]; then
    apply_args+=(--kvantum)
fi
if [[ "$with_icons" == '1' ]]; then
    apply_args+=(--icons)
fi
if [[ ${#apply_args[@]} -gt 0 ]]; then
    printf 'Run scripts/apply.sh'
    printf ' %s' "${apply_args[@]}"
    printf ' to select the installed optional themes in addition to GTK and GNOME Shell.\n'
else
    printf 'Run scripts/apply.sh to select Aura for GTK and GNOME Shell.\n'
fi
printf 'Run scripts/rollback.sh to restore the pre-installation state.\n'
