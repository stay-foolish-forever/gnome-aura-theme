#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

if [[ $# -ne 1 || ! "$1" =~ ^[0-9A-Za-z][0-9A-Za-z._+-]*$ ]]; then
    printf 'Usage: %s <version>\n' "$0" >&2
    exit 2
fi

VERSION="$1"
PACKAGE_NAME="gnome-aura-theme-$VERSION"
RELEASE_DIR="$ROOT_DIR/release"
PACKAGE_DIR="$RELEASE_DIR/$PACKAGE_NAME"
ARCHIVE="$RELEASE_DIR/$PACKAGE_NAME.tar.xz"
STATIC_TARGETS=(Aura GDM Kvantum icons libadwaita)
SOURCE_PATHS=(.gitignore .github CONTRIBUTING.md LICENSE Makefile README.md assets docs scripts src)

"$ROOT_DIR/scripts/build.sh"

rm -rf -- "$PACKAGE_DIR"
rm -f -- "$ARCHIVE" "$ARCHIVE.sha256"
mkdir -p "$PACKAGE_DIR/dist"

for path in "${SOURCE_PATHS[@]}"; do
    cp -a "$ROOT_DIR/$path" "$PACKAGE_DIR/"
done
for target in "${STATIC_TARGETS[@]}"; do
    cp -a "$ROOT_DIR/dist/$target" "$PACKAGE_DIR/dist/"
done

tar -cJf "$ARCHIVE" -C "$RELEASE_DIR" "$PACKAGE_NAME"
(
    cd "$RELEASE_DIR"
    sha256sum "$PACKAGE_NAME.tar.xz" > "$PACKAGE_NAME.tar.xz.sha256"
    sha256sum -c "$PACKAGE_NAME.tar.xz.sha256"
)
tar -tJf "$ARCHIVE" >/dev/null

printf 'Packaged %s\n' "$ARCHIVE"
printf 'Qt Wayland decorations are not bundled; build them locally with scripts/build-decorations.sh.\n'
