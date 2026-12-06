#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TARGET_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/themes/Aura"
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

rm -rf -- "$TARGET_DIR"
printf 'Removed %s\n' "$TARGET_DIR"

if [[ "$with_libadwaita" == '1' && -f "$LIBADWAITA_TARGET" ]]; then
    if [[ -f "$ROOT_DIR/dist/libadwaita/gtk.css" ]] && cmp -s "$ROOT_DIR/dist/libadwaita/gtk.css" "$LIBADWAITA_TARGET"; then
        rm -- "$LIBADWAITA_TARGET"
        rm -rf -- "$LIBADWAITA_ASSETS_TARGET"
        printf 'Removed %s\n' "$LIBADWAITA_TARGET"
    else
        printf 'Skipped modified or unverified %s\n' "$LIBADWAITA_TARGET" >&2
    fi
fi

if [[ "$with_kvantum" == '1' && -d "$KVANTUM_TARGET" ]]; then
    if [[ -f "$ROOT_DIR/dist/Kvantum/Aura/Aura.kvconfig" && -f "$ROOT_DIR/dist/Kvantum/Aura/Aura.svg" ]] \
        && cmp -s "$ROOT_DIR/dist/Kvantum/Aura/Aura.kvconfig" "$KVANTUM_TARGET/Aura.kvconfig" \
        && cmp -s "$ROOT_DIR/dist/Kvantum/Aura/Aura.svg" "$KVANTUM_TARGET/Aura.svg"; then
        rm -rf -- "$KVANTUM_TARGET"
        printf 'Removed %s\n' "$KVANTUM_TARGET"
    else
        printf 'Skipped modified or unverified %s\n' "$KVANTUM_TARGET" >&2
    fi
fi

if [[ "$with_kvantum" == '1' && -f "$DECORATION_PLUGIN_TARGET" ]]; then
    if [[ -f "$ROOT_DIR/dist/QAuraDecorations/wayland-decoration-client/libaura.so" ]] \
        && cmp -s "$ROOT_DIR/dist/QAuraDecorations/wayland-decoration-client/libaura.so" "$DECORATION_PLUGIN_TARGET"; then
        rm -- "$DECORATION_PLUGIN_TARGET"
        printf 'Removed %s\n' "$DECORATION_PLUGIN_TARGET"
    else
        printf 'Skipped modified or unverified %s\n' "$DECORATION_PLUGIN_TARGET" >&2
    fi
fi

if [[ "$with_kvantum" == '1' && -d "$DECORATION_NOTICE_DIR" ]]; then
    if cmp -s "$ROOT_DIR/dist/QAuraDecorations/COPYRIGHT.QAuraDecorations" "$DECORATION_NOTICE_DIR/COPYRIGHT.QAuraDecorations" \
        && cmp -s "$ROOT_DIR/dist/QAuraDecorations/COPYING.QAuraDecorations" "$DECORATION_NOTICE_DIR/COPYING.QAuraDecorations" \
        && cmp -s "$ROOT_DIR/dist/QAuraDecorations/COPYING.GPL-3.0" "$DECORATION_NOTICE_DIR/COPYING.GPL-3.0" \
        && cmp -s "$ROOT_DIR/dist/QAuraDecorations/COPYING.Aura" "$DECORATION_NOTICE_DIR/COPYING.Aura"; then
        rm -- "$DECORATION_NOTICE_DIR/COPYRIGHT.QAuraDecorations" \
            "$DECORATION_NOTICE_DIR/COPYING.QAuraDecorations" \
            "$DECORATION_NOTICE_DIR/COPYING.GPL-3.0" \
            "$DECORATION_NOTICE_DIR/COPYING.Aura"
        rmdir "$DECORATION_NOTICE_DIR" 2>/dev/null || true
        printf 'Removed verified notices from %s\n' "$DECORATION_NOTICE_DIR"
    else
        printf 'Skipped modified or unverified %s\n' "$DECORATION_NOTICE_DIR" >&2
    fi
fi

if [[ "$with_icons" == '1' && -d "$ICON_THEME_TARGET" ]]; then
    if [[ -f "$ROOT_DIR/dist/icons/Aura-Icons/index.theme" ]] \
        && diff -qr "$ROOT_DIR/dist/icons/Aura-Icons" "$ICON_THEME_TARGET" >/dev/null; then
        rm -rf -- "$ICON_THEME_TARGET"
        printf 'Removed %s\n' "$ICON_THEME_TARGET"
    else
        printf 'Skipped modified or unverified %s\n' "$ICON_THEME_TARGET" >&2
    fi
fi

if [[ "$with_kvantum" == '1' ]]; then
    printf 'Select another Kvantum theme and Wayland decoration if Aura is still active.\n'
fi
if [[ "$with_icons" == '1' ]]; then
    printf 'Select another icon theme in GNOME and qt5ct/qt6ct if Aura-Icons is still active.\n'
fi
printf 'Reset GTK and Shell theme selections in GNOME if Aura is still selected.\n'
printf 'Use scripts/rollback.sh instead to restore the complete pre-installation state.\n'
