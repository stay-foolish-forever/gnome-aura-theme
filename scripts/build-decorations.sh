#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
BUILD_DIR="$ROOT_DIR/dist/.cmake-aura-decorations"
OUTPUT_DIR="$ROOT_DIR/dist/QAuraDecorations"

if ! command -v cmake >/dev/null 2>&1; then
    printf 'Error: cmake is required to build Aura Wayland decorations.\n' >&2
    exit 1
fi

rm -rf -- "$BUILD_DIR" "$OUTPUT_DIR"
cmake -S "$ROOT_DIR/src/wayland-decorations" -B "$BUILD_DIR" \
    -DCMAKE_BUILD_TYPE=Release \
    -DAURA_QT_PLUGINS_DIR="$OUTPUT_DIR"
cmake --build "$BUILD_DIR" --parallel
cmake --install "$BUILD_DIR"
cp "$ROOT_DIR/src/COPYRIGHT.QAuraDecorations" "$OUTPUT_DIR/COPYRIGHT.QAuraDecorations"
cp "$ROOT_DIR/src/COPYING.QAuraDecorations" "$OUTPUT_DIR/COPYING.QAuraDecorations"
cp "$ROOT_DIR/src/COPYING.GPL-3.0" "$OUTPUT_DIR/COPYING.GPL-3.0"
cp "$ROOT_DIR/src/COPYING.Aura" "$OUTPUT_DIR/COPYING.Aura"

printf 'Built %s\n' "$OUTPUT_DIR/wayland-decoration-client/libaura.so"
