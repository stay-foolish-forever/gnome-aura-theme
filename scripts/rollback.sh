#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/gnome-aura-theme"
THEME_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/themes/Aura"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-4.0"
KVANTUM_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/Kvantum"
ICON_THEME_TARGET="${XDG_DATA_HOME:-$HOME/.local/share}/icons/Aura-Icons"
LEGACY_ICON_THEME_TARGET="${XDG_DATA_HOME:-$HOME/.local/share}/icons/Colloid-Aura"
QT5CT_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/qt5ct/qt5ct.conf"
QT6CT_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/qt6ct/qt6ct.conf"
DECORATION_PLUGIN_TARGET="${AURA_QT_PLUGIN_DIR:-$HOME/.local/lib/qt6/plugins}/wayland-decoration-client/libaura.so"
DECORATION_NOTICE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/doc/QAuraDecorations"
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
had_kvantum_theme=-1
had_kvantum_config=-1
had_decoration_plugin=-1
had_decoration_notices=-1
had_icon_theme=-1
had_qt5ct_config=-1
had_qt6ct_config=-1
user_theme_enabled=0
while IFS= read -r line; do
    key=${line%%=*}
    value=${line#*=}
    case "$key" in
        had_theme) had_theme="$value" ;;
        had_libadwaita_css) had_libadwaita_css="$value" ;;
        had_libadwaita_assets) had_libadwaita_assets="$value" ;;
        had_kvantum_theme) had_kvantum_theme="$value" ;;
        had_kvantum_config) had_kvantum_config="$value" ;;
        had_decoration_plugin) had_decoration_plugin="$value" ;;
        had_decoration_notices) had_decoration_notices="$value" ;;
        had_icon_theme) had_icon_theme="$value" ;;
        had_qt5ct_config) had_qt5ct_config="$value" ;;
        had_qt6ct_config) had_qt6ct_config="$value" ;;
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
    if [[ "$had_kvantum_theme" == '1' && ! -d "$STATE_DIR/Kvantum/Aura" ]]; then
        printf 'Error: previous Kvantum theme is missing from the snapshot.\n' >&2
        exit 1
    fi
    if [[ "$had_kvantum_config" == '1' && ! -f "$STATE_DIR/Kvantum/kvantum.kvconfig" ]]; then
        printf 'Error: previous Kvantum configuration is missing from the snapshot.\n' >&2
        exit 1
    fi
    if [[ "$had_decoration_plugin" == '1' && ! -f "$STATE_DIR/QAuraDecorations/libaura.so" ]]; then
        printf 'Error: previous Aura Wayland decoration plugin is missing from the snapshot.\n' >&2
        exit 1
    fi
    if [[ "$had_decoration_notices" == '1' && ! -d "$STATE_DIR/QAuraDecorations/notices" ]]; then
        printf 'Error: previous Aura Wayland decoration license notices are missing from the snapshot.\n' >&2
        exit 1
    fi
    if [[ "$had_icon_theme" == '1' && ! -d "$STATE_DIR/icons/Aura-Icons" && ! -d "$STATE_DIR/icons/Colloid-Aura" ]]; then
        printf 'Error: previous icon theme is missing from the snapshot.\n' >&2
        exit 1
    fi
    if [[ "$had_qt5ct_config" == '1' && ! -f "$STATE_DIR/qt5ct/qt5ct.conf" ]]; then
        printf 'Error: previous qt5ct configuration is missing from the snapshot.\n' >&2
        exit 1
    fi
    if [[ "$had_qt6ct_config" == '1' && ! -f "$STATE_DIR/qt6ct/qt6ct.conf" ]]; then
        printf 'Error: previous qt6ct configuration is missing from the snapshot.\n' >&2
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
        icon_theme) gsettings set org.gnome.desktop.interface icon-theme "$value" ;;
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

if [[ "$had_kvantum_theme" != '-1' ]]; then
    rm -rf -- "$KVANTUM_DIR/Aura"
    if [[ "$had_kvantum_theme" == '1' ]]; then
        mkdir -p "$KVANTUM_DIR"
        cp -a "$STATE_DIR/Kvantum/Aura" "$KVANTUM_DIR/Aura"
    fi
fi

if [[ "$had_kvantum_config" != '-1' ]]; then
    if [[ "$had_kvantum_config" == '1' ]]; then
        mkdir -p "$KVANTUM_DIR"
        cp -a "$STATE_DIR/Kvantum/kvantum.kvconfig" "$KVANTUM_DIR/kvantum.kvconfig"
    else
        rm -f -- "$KVANTUM_DIR/kvantum.kvconfig"
    fi
fi

if [[ "$had_decoration_plugin" != '-1' ]]; then
    rm -f -- "$DECORATION_PLUGIN_TARGET"
    if [[ "$had_decoration_plugin" == '1' ]]; then
        mkdir -p "$(dirname -- "$DECORATION_PLUGIN_TARGET")"
        cp -a "$STATE_DIR/QAuraDecorations/libaura.so" "$DECORATION_PLUGIN_TARGET"
    fi
fi

if [[ "$had_decoration_notices" != '-1' ]]; then
    rm -rf -- "$DECORATION_NOTICE_DIR"
    if [[ "$had_decoration_notices" == '1' ]]; then
        mkdir -p "$(dirname -- "$DECORATION_NOTICE_DIR")"
        cp -a "$STATE_DIR/QAuraDecorations/notices" "$DECORATION_NOTICE_DIR"
    fi
fi

if [[ "$had_icon_theme" != '-1' ]]; then
    rm -rf -- "$ICON_THEME_TARGET" "$LEGACY_ICON_THEME_TARGET"
    if [[ "$had_icon_theme" == '1' ]]; then
        snapshot_dir="$STATE_DIR/icons/Aura-Icons"
        restore_target="$ICON_THEME_TARGET"
        if [[ ! -d "$snapshot_dir" && -d "$STATE_DIR/icons/Colloid-Aura" ]]; then
            snapshot_dir="$STATE_DIR/icons/Colloid-Aura"
            restore_target="$LEGACY_ICON_THEME_TARGET"
        fi
        mkdir -p "$(dirname -- "$restore_target")"
        cp -a "$snapshot_dir" "$restore_target"
    fi
fi

restore_qt_config() {
    local name="$1"
    local path="$2"
    local snapshot_state="$3"

    if [[ "$snapshot_state" != '-1' ]]; then
        if [[ "$snapshot_state" == '1' ]]; then
            mkdir -p "$(dirname -- "$path")"
            cp -a "$STATE_DIR/$name/$name.conf" "$path"
        else
            rm -f -- "$path"
        fi
    fi
}

restore_qt_config qt5ct "$QT5CT_CONFIG" "$had_qt5ct_config"
restore_qt_config qt6ct "$QT6CT_CONFIG" "$had_qt6ct_config"

if [[ "$had_kvantum_theme" == '-1' || "$had_kvantum_config" == '-1' ]]; then
    printf 'Skipped Kvantum restoration because the older snapshot has no Kvantum state.\n'
fi
if [[ "$had_decoration_plugin" == '-1' || "$had_decoration_notices" == '-1' ]]; then
    printf 'Skipped incomplete Wayland decoration restoration because the older snapshot has no plugin or license-notice state.\n'
fi
if [[ "$had_icon_theme" == '-1' || "$had_qt5ct_config" == '-1' || "$had_qt6ct_config" == '-1' ]]; then
    printf 'Skipped icon theme or Qt icon configuration restoration because the older snapshot has incomplete icon state.\n'
fi

rm -rf -- "$STATE_DIR"
printf 'Restored the pre-installation theme, configuration, and GNOME settings.\n'
printf 'Restart applications or log out and back in if the previous theme does not refresh.\n'
