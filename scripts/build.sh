#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
DIST_DIR="$ROOT_DIR/dist"
THEME_DIR="$DIST_DIR/Aura"
ICON_THEME_DIR="$DIST_DIR/icons/Aura-Icons"

copy_assets() {
    local source_dir="$1"
    local target_dir="$2"

    [[ -d "$source_dir" ]] || return 0
    mkdir -p "$target_dir"
    cp -a "$source_dir/." "$target_dir/"
}

rm -rf -- "$THEME_DIR" "$DIST_DIR/libadwaita" "$DIST_DIR/Kvantum" "$DIST_DIR/icons"
mkdir -p "$THEME_DIR/gnome-shell" "$THEME_DIR/gtk-3.0" "$THEME_DIR/gtk-4.0" "$DIST_DIR/libadwaita" "$DIST_DIR/Kvantum/Aura" "$DIST_DIR/icons"

cp "$ROOT_DIR/src/main/gnome-shell/gnome-shell.css" "$THEME_DIR/gnome-shell/gnome-shell.css"
cp "$ROOT_DIR/src/main/gtk-3.0/gtk.css" "$THEME_DIR/gtk-3.0/gtk.css"
cp "$ROOT_DIR/src/main/gtk-4.0/gtk.css" "$THEME_DIR/gtk-4.0/gtk.css"
cp "$ROOT_DIR/src/main/libadwaita/gtk.css" "$DIST_DIR/libadwaita/gtk.css"
cp "$ROOT_DIR/src/main/kvantum/Aura.kvconfig" "$DIST_DIR/Kvantum/Aura/Aura.kvconfig"
cp "$ROOT_DIR/src/main/kvantum/Aura.svg" "$DIST_DIR/Kvantum/Aura/Aura.svg"
cp "$ROOT_DIR/src/COPYRIGHT.Kvantum" "$DIST_DIR/Kvantum/Aura/COPYRIGHT.Kvantum"
cp "$ROOT_DIR/src/COPYING.Kvantum" "$DIST_DIR/Kvantum/Aura/COPYING.Kvantum"

copy_assets "$ROOT_DIR/src/main/icons" "$ICON_THEME_DIR"
cp "$ROOT_DIR/src/COPYRIGHT.Colloid" "$ICON_THEME_DIR/COPYRIGHT.Colloid"
cp "$ROOT_DIR/src/COPYING.Colloid" "$ICON_THEME_DIR/COPYING.Colloid"
cp "$ROOT_DIR/src/COPYRIGHT.Yaru" "$ICON_THEME_DIR/COPYRIGHT.Yaru"
copy_assets "$ROOT_DIR/src/main/gnome-shell/assets" "$THEME_DIR/gnome-shell/assets"
copy_assets "$ROOT_DIR/src/main/gtk-3.0/assets" "$THEME_DIR/gtk-3.0/assets"
copy_assets "$ROOT_DIR/src/main/gtk-4.0/assets" "$THEME_DIR/gtk-4.0/assets"
cp "$ROOT_DIR/src/index.theme" "$THEME_DIR/index.theme"
cp "$ROOT_DIR/src/COPYRIGHT.Yaru" "$THEME_DIR/COPYRIGHT.Yaru"

printf 'Built %s\n' "$THEME_DIR"
printf 'Built %s\n' "$DIST_DIR/libadwaita/gtk.css"
printf 'Built %s\n' "$DIST_DIR/Kvantum/Aura"
printf 'Built %s\n' "$ICON_THEME_DIR"
