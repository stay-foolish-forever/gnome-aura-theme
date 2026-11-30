#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/gnome-aura-theme"
THEME_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/themes/Aura"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-4.0"
USER_THEME_UUID='user-theme@gnome-shell-extensions.gcampax.github.com'

if [[ $# -gt 1 || ( $# -eq 1 && "$1" != '--check' ) ]]; then
    printf 'Usage: %s [--check]\n' "$0" >&2
    exit 2
fi

if [[ ! -f "$STATE_DIR/manifest.conf" || ! -f "$STATE_DIR/files.conf" || ! -f "$STATE_DIR/settings.conf" ]]; then
    printf 'Error: no complete rollback snapshot found in %s\n' "$STATE_DIR" >&2
    exit 1
fi

had_theme=0
had_libadwaita_css=0
had_libadwaita_assets=0
user_theme_enabled=0
while IFS= read -r line; do
    key=${line%%=*}
    value=${line#*=}
    case "$key" in
        had_theme) had_theme="$value" ;;
        had_libadwaita_css) had_libadwaita_css="$value" ;;
        had_libadwaita_assets) had_libadwaita_assets="$value" ;;
        user_theme_enabled) user_theme_enabled="$value" ;;
    esac
done < "$STATE_DIR/files.conf"

if [[ $# -eq 1 ]]; then
    if [[ "$had_theme" == '1' && ! -d "$STATE_DIR/theme" ]]; then
        printf 'Error: previous theme is missing from the snapshot.\n' >&2
        exit 1
    fi
    if [[ "$had_libadwaita_css" == '1' && ! -f "$STATE_DIR/gtk-4.0/gtk.css" ]]; then
        printf 'Error: previous GTK 4 stylesheet is missing from the snapshot.\n' >&2
        exit 1
    fi
    if [[ "$had_libadwaita_assets" == '1' && ! -d "$STATE_DIR/gtk-4.0/aura-assets" ]]; then
        printf 'Error: previous libadwaita assets are missing from the snapshot.\n' >&2
        exit 1
    fi
    printf 'Rollback snapshot is complete: %s\n' "$STATE_DIR"
    exit 0
fi

while IFS= read -r line; do
    key=${line%%=*}
    value=${line#*=}
    case "$key" in
        gtk_theme) gsettings set org.gnome.desktop.interface gtk-theme "$value" ;;
        color_scheme) gsettings set org.gnome.desktop.interface color-scheme "$value" ;;
        shell_theme)
            if gsettings writable org.gnome.shell.extensions.user-theme name >/dev/null 2>&1; then
                gsettings set org.gnome.shell.extensions.user-theme name "$value"
            fi
            ;;
    esac
done < "$STATE_DIR/settings.conf"

enabled_extensions=$(python3 - "$USER_THEME_UUID" "$user_theme_enabled" "$(gsettings get org.gnome.shell enabled-extensions)" <<'PY'
import ast
import sys
extensions = ast.literal_eval(sys.argv[3])
uuid = sys.argv[1]
was_enabled = sys.argv[2] == '1'
if was_enabled and uuid not in extensions:
    extensions.append(uuid)
if not was_enabled and uuid in extensions:
    extensions.remove(uuid)
print(repr(extensions))
PY
)
gsettings set org.gnome.shell enabled-extensions "$enabled_extensions"

rm -rf -- "$THEME_DIR"
if [[ "$had_theme" == '1' ]]; then
    mkdir -p "$(dirname -- "$THEME_DIR")"
    cp -a "$STATE_DIR/theme" "$THEME_DIR"
fi

mkdir -p "$CONFIG_DIR"
if [[ "$had_libadwaita_css" == '1' ]]; then
    cp -a "$STATE_DIR/gtk-4.0/gtk.css" "$CONFIG_DIR/gtk.css"
else
    rm -f -- "$CONFIG_DIR/gtk.css"
fi

rm -rf -- "$CONFIG_DIR/aura-assets"
if [[ "$had_libadwaita_assets" == '1' ]]; then
    cp -a "$STATE_DIR/gtk-4.0/aura-assets" "$CONFIG_DIR/aura-assets"
fi

rm -rf -- "$STATE_DIR"
printf 'Restored the pre-installation theme, configuration, and GNOME settings.\n'
printf 'Restart applications or log out and back in if the previous theme does not refresh.\n'
