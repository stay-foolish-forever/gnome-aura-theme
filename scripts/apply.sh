#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
THEME_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/themes/Aura"
USER_THEME_UUID='user-theme@gnome-shell-extensions.gcampax.github.com'

if [[ ! -f "$THEME_DIR/gnome-shell/gnome-shell.css" || ! -f "$THEME_DIR/gtk-3.0/gtk.css" || ! -f "$THEME_DIR/gtk-4.0/gtk.css" ]]; then
    printf 'Error: Aura is not installed. Run scripts/install.sh first.\n' >&2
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

printf 'Applied Aura to GTK and GNOME Shell settings.\n'
if ! gnome-extensions info "$USER_THEME_UUID" >/dev/null 2>&1; then
    printf 'User Themes is installed but not visible to this session yet. Log out and back in to load it.\n'
else
    printf 'User Themes is enabled. Restart applications if they do not refresh automatically.\n'
fi
printf 'Rollback with scripts/rollback.sh.\n'
