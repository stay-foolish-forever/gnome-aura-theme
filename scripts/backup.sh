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

snapshot_kvantum() {
    if ! grep -q '^had_kvantum_theme=' "$STATE_DIR/files.conf"; then
        if [[ -d "$KVANTUM_DIR/Aura" ]]; then
            mkdir -p "$STATE_DIR/Kvantum"
            cp -a "$KVANTUM_DIR/Aura" "$STATE_DIR/Kvantum/Aura"
            printf 'had_kvantum_theme=1\n' >> "$STATE_DIR/files.conf"
        else
            printf 'had_kvantum_theme=0\n' >> "$STATE_DIR/files.conf"
        fi
    fi

    if ! grep -q '^had_kvantum_config=' "$STATE_DIR/files.conf"; then
        if [[ -e "$KVANTUM_DIR/kvantum.kvconfig" || -L "$KVANTUM_DIR/kvantum.kvconfig" ]]; then
            mkdir -p "$STATE_DIR/Kvantum"
            cp -a "$KVANTUM_DIR/kvantum.kvconfig" "$STATE_DIR/Kvantum/kvantum.kvconfig"
            printf 'had_kvantum_config=1\n' >> "$STATE_DIR/files.conf"
        else
            printf 'had_kvantum_config=0\n' >> "$STATE_DIR/files.conf"
        fi
    fi
}

snapshot_decorations() {
    if ! grep -q '^had_decoration_plugin=' "$STATE_DIR/files.conf"; then
        if [[ -e "$DECORATION_PLUGIN_TARGET" || -L "$DECORATION_PLUGIN_TARGET" ]]; then
            mkdir -p "$STATE_DIR/QAuraDecorations"
            cp -a "$DECORATION_PLUGIN_TARGET" "$STATE_DIR/QAuraDecorations/libaura.so"
            printf 'had_decoration_plugin=1\n' >> "$STATE_DIR/files.conf"
        else
            printf 'had_decoration_plugin=0\n' >> "$STATE_DIR/files.conf"
        fi
    fi

    if ! grep -q '^had_decoration_notices=' "$STATE_DIR/files.conf"; then
        if [[ -d "$DECORATION_NOTICE_DIR" ]]; then
            mkdir -p "$STATE_DIR/QAuraDecorations"
            cp -a "$DECORATION_NOTICE_DIR" "$STATE_DIR/QAuraDecorations/notices"
            printf 'had_decoration_notices=1\n' >> "$STATE_DIR/files.conf"
        else
            printf 'had_decoration_notices=0\n' >> "$STATE_DIR/files.conf"
        fi
    fi
}

snapshot_icons() {
    if ! grep -q '^had_icon_theme=' "$STATE_DIR/files.conf"; then
        if [[ -d "$ICON_THEME_TARGET" ]]; then
            mkdir -p "$STATE_DIR/icons"
            cp -a "$ICON_THEME_TARGET" "$STATE_DIR/icons/Aura-Icons"
            printf 'had_icon_theme=1\n' >> "$STATE_DIR/files.conf"
        elif [[ -d "$LEGACY_ICON_THEME_TARGET" ]]; then
            mkdir -p "$STATE_DIR/icons"
            cp -a "$LEGACY_ICON_THEME_TARGET" "$STATE_DIR/icons/Colloid-Aura"
            printf 'had_icon_theme=1\n' >> "$STATE_DIR/files.conf"
        else
            printf 'had_icon_theme=0\n' >> "$STATE_DIR/files.conf"
        fi
    fi
}

snapshot_qt_config() {
    local name="$1"
    local path="$2"

    if ! grep -q "^had_${name}_config=" "$STATE_DIR/files.conf"; then
        if [[ -e "$path" || -L "$path" ]]; then
            mkdir -p "$STATE_DIR/$name"
            cp -a "$path" "$STATE_DIR/$name/$name.conf"
            printf 'had_%s_config=1\n' "$name" >> "$STATE_DIR/files.conf"
        else
            printf 'had_%s_config=0\n' "$name" >> "$STATE_DIR/files.conf"
        fi
    fi
}

if [[ -f "$STATE_DIR/manifest.conf" ]]; then
    snapshot_kvantum
    snapshot_decorations
    snapshot_icons
    snapshot_qt_config qt5ct "$QT5CT_CONFIG"
    snapshot_qt_config qt6ct "$QT6CT_CONFIG"
    if ! grep -q '^icon_theme=' "$STATE_DIR/settings.conf"; then
        printf 'icon_theme=%s\n' "$(gsettings get org.gnome.desktop.interface icon-theme)" >> "$STATE_DIR/settings.conf"
    fi
    printf 'Rollback snapshot already exists: %s\n' "$STATE_DIR"
    exit 0
fi

if [[ -e "$STATE_DIR" ]]; then
    printf 'Error: incomplete rollback state exists: %s\n' "$STATE_DIR" >&2
    exit 1
fi

mkdir -p "$STATE_DIR/gtk-4.0"

if [[ -d "$THEME_DIR" ]]; then
    cp -a "$THEME_DIR" "$STATE_DIR/theme"
    printf 'had_theme=1\n' > "$STATE_DIR/files.conf"
else
    printf 'had_theme=0\n' > "$STATE_DIR/files.conf"
fi

if [[ -e "$CONFIG_DIR/gtk.css" || -L "$CONFIG_DIR/gtk.css" ]]; then
    cp -a "$CONFIG_DIR/gtk.css" "$STATE_DIR/gtk-4.0/gtk.css"
    printf 'had_libadwaita_css=1\n' >> "$STATE_DIR/files.conf"
else
    printf 'had_libadwaita_css=0\n' >> "$STATE_DIR/files.conf"
fi

if [[ -d "$CONFIG_DIR/aura-assets" ]]; then
    cp -a "$CONFIG_DIR/aura-assets" "$STATE_DIR/gtk-4.0/aura-assets"
    printf 'had_libadwaita_assets=1\n' >> "$STATE_DIR/files.conf"
else
    printf 'had_libadwaita_assets=0\n' >> "$STATE_DIR/files.conf"
fi

snapshot_kvantum
snapshot_decorations
snapshot_icons
snapshot_qt_config qt5ct "$QT5CT_CONFIG"
snapshot_qt_config qt6ct "$QT6CT_CONFIG"

user_theme_enabled=$(python3 - "$USER_THEME_UUID" "$(gsettings get org.gnome.shell enabled-extensions)" <<'PY'
import ast
import sys
extensions = ast.literal_eval(sys.argv[2])
print(int(sys.argv[1] in extensions))
PY
)
printf 'user_theme_enabled=%s\n' "$user_theme_enabled" >> "$STATE_DIR/files.conf"

{
    printf 'gtk_theme=%s\n' "$(gsettings get org.gnome.desktop.interface gtk-theme)"
    printf 'icon_theme=%s\n' "$(gsettings get org.gnome.desktop.interface icon-theme)"
    printf 'color_scheme=%s\n' "$(gsettings get org.gnome.desktop.interface color-scheme)"
    if gsettings writable org.gnome.shell.extensions.user-theme name >/dev/null 2>&1; then
        printf 'shell_theme=%s\n' "$(gsettings get org.gnome.shell.extensions.user-theme name)"
    else
        printf "shell_theme=''\n"
    fi
} > "$STATE_DIR/settings.conf"

printf 'manifest_version=1\n' > "$STATE_DIR/manifest.conf"
printf 'Created rollback snapshot: %s\n' "$STATE_DIR"
