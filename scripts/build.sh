#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
DIST_DIR="$ROOT_DIR/dist"
THEME_DIR="$DIST_DIR/Aura"
ICON_THEME_DIR="$DIST_DIR/icons/Aura-Icons"
GDM_THEME_DIR="$DIST_DIR/GDM/Aura"

copy_assets() {
    local source_dir="$1"
    local target_dir="$2"

    [[ -d "$source_dir" ]] || return 0
    mkdir -p "$target_dir"
    cp -a "$source_dir/." "$target_dir/"
}

if ! command -v glib-compile-resources >/dev/null 2>&1; then
    printf 'Error: glib-compile-resources is required to build the GDM theme.\n' >&2
    exit 1
fi

rm -rf -- "$THEME_DIR" "$DIST_DIR/libadwaita" "$DIST_DIR/Kvantum" "$DIST_DIR/icons" "$DIST_DIR/GDM"
mkdir -p "$THEME_DIR/gnome-shell" "$THEME_DIR/gtk-3.0" "$THEME_DIR/gtk-4.0" "$DIST_DIR/libadwaita" "$DIST_DIR/Kvantum/Aura" "$DIST_DIR/icons" "$GDM_THEME_DIR"

cp "$ROOT_DIR/src/main/gnome-shell/gnome-shell.css" "$THEME_DIR/gnome-shell/gnome-shell.css"
cp "$ROOT_DIR/src/main/gtk-3.0/gtk.css" "$THEME_DIR/gtk-3.0/gtk.css"
cp "$ROOT_DIR/src/main/gtk-4.0/gtk.css" "$THEME_DIR/gtk-4.0/gtk.css"
cp "$ROOT_DIR/src/main/libadwaita/gtk.css" "$DIST_DIR/libadwaita/gtk.css"
cp "$ROOT_DIR/LICENSE" "$DIST_DIR/libadwaita/LICENSE"
cp "$ROOT_DIR/src/COPYING.Aura" "$DIST_DIR/libadwaita/COPYING.Aura"
cp "$ROOT_DIR/src/main/kvantum/Aura.kvconfig" "$DIST_DIR/Kvantum/Aura/Aura.kvconfig"
cp "$ROOT_DIR/src/main/kvantum/Aura.svg" "$DIST_DIR/Kvantum/Aura/Aura.svg"
cp "$ROOT_DIR/src/COPYRIGHT.Kvantum" "$DIST_DIR/Kvantum/Aura/COPYRIGHT.Kvantum"
cp "$ROOT_DIR/src/COPYING.Kvantum" "$DIST_DIR/Kvantum/Aura/COPYING.Kvantum"
cp "$ROOT_DIR/src/COPYING.Aura" "$DIST_DIR/Kvantum/Aura/COPYING.Aura"

copy_assets "$ROOT_DIR/src/main/icons" "$ICON_THEME_DIR"
cp "$ROOT_DIR/src/COPYRIGHT.Colloid" "$ICON_THEME_DIR/COPYRIGHT.Colloid"
cp "$ROOT_DIR/src/COPYING.Colloid" "$ICON_THEME_DIR/COPYING.Colloid"
cp "$ROOT_DIR/src/COPYRIGHT.Yaru" "$ICON_THEME_DIR/COPYRIGHT.Yaru"
cp "$ROOT_DIR/src/COPYING.Aura" "$ICON_THEME_DIR/COPYING.Aura"
copy_assets "$ROOT_DIR/src/main/gnome-shell/assets" "$THEME_DIR/gnome-shell/assets"
copy_assets "$ROOT_DIR/src/main/gtk-3.0/assets" "$THEME_DIR/gtk-3.0/assets"
copy_assets "$ROOT_DIR/src/main/gtk-4.0/assets" "$THEME_DIR/gtk-4.0/assets"
cp "$ROOT_DIR/src/index.theme" "$THEME_DIR/index.theme"
cp "$ROOT_DIR/src/COPYRIGHT.Yaru" "$THEME_DIR/COPYRIGHT.Yaru"
cp "$ROOT_DIR/src/COPYING.GPL-3.0" "$THEME_DIR/COPYING.GPL-3.0"
cp "$ROOT_DIR/src/COPYING.LGPL-2.1" "$THEME_DIR/COPYING.LGPL-2.1"
cp "$ROOT_DIR/src/COPYING.Aura" "$THEME_DIR/COPYING.Aura"

{
    cat "$ROOT_DIR/src/main/gnome-shell/gnome-shell.css"
    printf '\n'
    cat "$ROOT_DIR/src/gdm/gdm-overrides.css"
} > "$GDM_THEME_DIR/gdm.css"
glib-compile-resources "$ROOT_DIR/src/gdm/gnome-shell-theme.gresource.xml" \
    --sourcedir="$ROOT_DIR/src/main/gnome-shell" \
    --sourcedir="$ROOT_DIR/src/gdm" \
    --sourcedir="$GDM_THEME_DIR" \
    --target="$GDM_THEME_DIR/gnome-shell-theme.gresource"
rm "$GDM_THEME_DIR/gdm.css"
cp "$ROOT_DIR/src/COPYRIGHT.Yaru" "$GDM_THEME_DIR/COPYRIGHT.Yaru"
cp "$ROOT_DIR/src/COPYING.GPL-3.0" "$GDM_THEME_DIR/COPYING.GPL-3.0"
cp "$ROOT_DIR/src/COPYING.LGPL-2.1" "$GDM_THEME_DIR/COPYING.LGPL-2.1"
cp "$ROOT_DIR/src/COPYING.Aura" "$GDM_THEME_DIR/COPYING.Aura"

printf 'Built %s\n' "$THEME_DIR"
printf 'Built %s\n' "$DIST_DIR/libadwaita/gtk.css"
printf 'Built %s\n' "$DIST_DIR/Kvantum/Aura"
printf 'Built %s\n' "$ICON_THEME_DIR"
printf 'Built %s\n' "$GDM_THEME_DIR/gnome-shell-theme.gresource"
