#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
THEME_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/themes/Aura"
KVANTUM_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/Kvantum"
KVANTUM_THEME_DIR="$KVANTUM_DIR/Aura"
ICON_THEME_TARGET="${XDG_DATA_HOME:-$HOME/.local/share}/icons/Aura-Icons"
DECORATION_PLUGIN_TARGET="${AURA_QT_PLUGIN_DIR:-$HOME/.local/lib/qt6/plugins}/wayland-decoration-client/libaura.so"
USER_THEME_UUID='user-theme@gnome-shell-extensions.gcampax.github.com'
with_kvantum=0
with_icons=0

for arg in "$@"; do
    case "$arg" in
        --kvantum) with_kvantum=1 ;;
        --icons) with_icons=1 ;;
        *)
            printf 'Usage: %s [--kvantum] [--icons]\n' "$0" >&2
            exit 2
            ;;
    esac
done

if [[ ! -f "$THEME_DIR/gnome-shell/gnome-shell.css" || ! -f "$THEME_DIR/gtk-3.0/gtk.css" || ! -f "$THEME_DIR/gtk-4.0/gtk.css" ]]; then
    printf 'Error: Aura is not installed. Run scripts/install.sh first.\n' >&2
    exit 1
fi

if [[ "$with_kvantum" == '1' && ( ! -f "$KVANTUM_THEME_DIR/Aura.kvconfig" || ! -f "$KVANTUM_THEME_DIR/Aura.svg" ) ]]; then
    printf 'Error: Aura for Kvantum is not installed. Run scripts/install.sh --kvantum first.\n' >&2
    exit 1
fi

if [[ "$with_kvantum" == '1' && ! -f "$DECORATION_PLUGIN_TARGET" ]]; then
    printf 'Error: Aura Wayland decorations are not installed. Run scripts/install.sh --kvantum first.\n' >&2
    exit 1
fi

if [[ "$with_icons" == '1' && ! -f "$ICON_THEME_TARGET/index.theme" ]]; then
    printf 'Error: Aura-Icons is not installed. Run scripts/install.sh --icons first.\n' >&2
    exit 1
fi

"$ROOT_DIR/scripts/backup.sh"

enabled_extensions=$(python3 - "$USER_THEME_UUID" "$(gsettings get org.gnome.shell enabled-extensions)" <<'PY'
import ast
import sys
extensions = ast.literal_eval(sys.argv[2])
if sys.argv[1] not in extensions:
    extensions.append(sys.argv[1])
print(repr(extensions))
PY
)
gsettings set org.gnome.shell enabled-extensions "$enabled_extensions"
gsettings set org.gnome.shell.extensions.user-theme name 'Aura'
gsettings set org.gnome.desktop.interface gtk-theme 'Aura'
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'

if [[ "$with_icons" == '1' ]]; then
    gsettings set org.gnome.desktop.interface icon-theme 'Aura-Icons'
    python3 - "${XDG_CONFIG_HOME:-$HOME/.config}/qt5ct/qt5ct.conf" "${XDG_CONFIG_HOME:-$HOME/.config}/qt6ct/qt6ct.conf" <<'PY'
import re
import sys
from pathlib import Path

for filename in sys.argv[1:]:
    path = Path(filename)
    lines = path.read_text().splitlines() if path.exists() else []
    output = []
    in_appearance = False
    seen_appearance = False
    written = False

    for line in lines:
        stripped = line.strip()
        if stripped.startswith('[') and stripped.endswith(']'):
            if in_appearance and not written:
                output.append('icon_theme=Aura-Icons')
            in_appearance = stripped.lower() == '[appearance]'
            seen_appearance = seen_appearance or in_appearance
            written = False
            output.append(line)
        elif in_appearance and re.match(r'(?i)^\s*icon_theme\s*=', line):
            if not written:
                output.append('icon_theme=Aura-Icons')
                written = True
        else:
            output.append(line)

    if in_appearance and not written:
        output.append('icon_theme=Aura-Icons')
    if not seen_appearance:
        if output and output[-1].strip():
            output.append('')
        output.extend(('[Appearance]', 'icon_theme=Aura-Icons'))

    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_name(path.name + '.aura-tmp')
    temporary.write_text('\n'.join(output) + '\n')
    temporary.replace(path)
PY
    printf 'Selected Aura-Icons for GNOME, qt5ct, and qt6ct.\n'
fi

if [[ "$with_kvantum" == '1' ]]; then
    python3 - "$KVANTUM_DIR/kvantum.kvconfig" <<'PY'
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
lines = path.read_text().splitlines() if path.exists() else []
output = []
in_general = False
seen_general = False
written = False

for line in lines:
    stripped = line.strip()
    if stripped.startswith('[') and stripped.endswith(']'):
        if in_general and not written:
            output.append('theme=Aura')
        in_general = stripped.lower() == '[general]'
        seen_general = seen_general or in_general
        written = False
        output.append(line)
    elif in_general and re.match(r'(?i)^\s*theme\s*=', line):
        if not written:
            output.append('theme=Aura')
            written = True
    else:
        output.append(line)

if in_general and not written:
    output.append('theme=Aura')
if not seen_general:
    if output and output[-1].strip():
        output.append('')
    output.extend(('[General]', 'theme=Aura'))

path.parent.mkdir(parents=True, exist_ok=True)
temporary = path.with_name(path.name + '.aura-tmp')
temporary.write_text('\n'.join(output) + '\n')
temporary.replace(path)
PY
    printf 'Selected Aura in %s.\n' "$KVANTUM_DIR/kvantum.kvconfig"
fi

printf 'Applied Aura to GTK and GNOME Shell settings.\n'
if ! gnome-extensions info "$USER_THEME_UUID" >/dev/null 2>&1; then
    printf 'User Themes is installed but not visible to this session yet. Log out and back in to load it.\n'
else
    printf 'User Themes is enabled. Restart applications if they do not refresh automatically.\n'
fi
if [[ "$with_kvantum" == '1' ]]; then
    printf 'Qt 6 environment: QT_QPA_PLATFORMTHEME=qt6ct QT_WAYLAND_DECORATION=aura\n'
    printf 'Set Application Style to Kvantum in qt6ct and leave QT_STYLE_OVERRIDE unset.\n'
    printf 'Include %s in QT_PLUGIN_PATH, then restart Qt applications.\n' "$(dirname -- "$(dirname -- "$DECORATION_PLUGIN_TARGET")")"
fi
printf 'Rollback with scripts/rollback.sh.\n'
