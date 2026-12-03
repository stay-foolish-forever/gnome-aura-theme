# Architecture

## Standalone theme

Aura is a self-contained GNOME Shell, GTK, and Kvantum theme. Its GNOME/GTK
geometry and widget styling are derived from Yaru 26.04.5.1ubuntu, while its
colors and recolored assets use the Aura palette. The Yaru-derived sources are
maintained directly as Aura stylesheets, not imported or overlaid at build
time. The Kvantum configuration and SVG element atlas are derived from
KvGnomeDark and adapted to Aura's palette and control metrics. The Qt 6
Wayland decoration plugin is derived from Qt's Adwaita decoration and applies
Aura colors and 8px top-frame corners to client-side title bars and frames. It
does not clip application content to round the bottom corners.

Each desktop theme target owns a complete CSS file and all resources referenced
by that file. GTK uses relative `assets/` paths, and GNOME Shell resource URLs
have been rewritten to local paths. The optional libadwaita user stylesheet is
the exception: it contains named colors, color variables, and an 8px window
corner radius override, with no other geometry, widget rules, or assets, so
libadwaita otherwise retains its native layout.

The Kvantum target contains a complete `.kvconfig` and matching SVG atlas. It
covers Qt Widgets states without depending on a system Kvantum theme. It does
not install KDE color schemes, Plasma or KWin themes, or Qt Quick/QML styles.
QAuraDecorations covers native Qt 6 Wayland title bars and frames rather than
Mutter's server-side decorations. It does not target Qt 5, X11/XWayland, or
Flatpak runtimes.

Do not add Yaru imports, resource-URI dependencies, or build-time copies from
system themes. Preserve Yaru-derived dimensions, spacing, typography, radii,
shadows, and other geometry when changing Aura colors.

## Source layout

```text
src/
├── index.theme
├── COPYRIGHT.Yaru
├── COPYRIGHT.Kvantum
├── COPYING.Kvantum
├── COPYRIGHT.QAuraDecorations
├── COPYING.QAuraDecorations
├── wayland-decorations/
│   ├── CMakeLists.txt
│   └── aura/
│       ├── main.cpp
│       ├── aura.json
│       ├── qwaylandauradecoration.cpp
│       └── qwaylandauradecoration_p.h
└── main/
    ├── gnome-shell/
    │   ├── gnome-shell.css
    │   └── assets/
    ├── gtk-3.0/
    │   ├── gtk.css
    │   └── assets/
    ├── gtk-4.0/
    │   ├── gtk.css
    │   └── assets/
    ├── libadwaita/
    │   └── gtk.css
    └── kvantum/
        ├── Aura.kvconfig
        └── Aura.svg
```

The stylesheets are plain CSS rather than SCSS. GTK 3 uses GTK-specific
functions such as `alpha()`, and GTK 4 uses modern relative color syntax that
the project's former `sassc` compiler cannot parse. The build therefore copies
these standalone sources without transforming them.

`COPYRIGHT.Yaru` preserves the upstream notices for Yaru-derived CSS and assets.
Original project code remains under the project license; Yaru-derived portions
retain their upstream licenses. `COPYRIGHT.Kvantum` and `COPYING.Kvantum`
similarly preserve the notices and GPL-3.0+ terms for Kvantum-derived files.
`COPYRIGHT.QAuraDecorations` and `COPYING.QAuraDecorations` preserve the Qt
notices and LGPL-3.0-only terms for the decoration plugin.

## Build

`scripts/build.sh` uses only standard file operations. It recreates `dist/Aura`,
`dist/libadwaita`, and `dist/Kvantum/Aura`, copies the standalone targets and
their required assets, and adds theme metadata and copyright notices. It
neither reads installed themes nor requires Sass or Kvantum at build time.
`scripts/build-decorations.sh` separately configures and compiles the Qt 6
plugin with CMake, then installs it into `dist/QAuraDecorations`. The top-level
`make build` runs both steps. The decoration build requires the Qt private
development packages and is tied to the Qt build used at compile time.

```text
dist/
├── Aura/
│   ├── index.theme
│   ├── COPYRIGHT.Yaru
│   ├── gnome-shell/
│   │   ├── gnome-shell.css
│   │   └── assets/
│   ├── gtk-3.0/
│   │   ├── gtk.css
│   │   └── assets/
│   └── gtk-4.0/
│       ├── gtk.css
│       └── assets/
├── libadwaita/
│   └── gtk.css
├── Kvantum/
│   └── Aura/
│       ├── Aura.kvconfig
│       ├── Aura.svg
│       ├── COPYRIGHT.Kvantum
│       └── COPYING.Kvantum
└── QAuraDecorations/
    ├── wayland-decoration-client/
    │   └── libaura.so
    ├── COPYRIGHT.QAuraDecorations
    └── COPYING.QAuraDecorations
```

## Installation

The installer copies `dist/Aura` to `~/.local/share/themes/Aura`. With the
explicit `--libadwaita` option, it also installs the color-only `gtk.css` under
`~/.config/gtk-4.0/`. With `--kvantum`, it installs the theme under
`~/.config/Kvantum/Aura/` and the decoration plugin under
`~/.local/lib/qt6/plugins/wayland-decoration-client/`. The options may be
combined. Installation and activation remain separate.

`scripts/apply.sh --kvantum` applies the GNOME settings and selects Aura in
`~/.config/Kvantum/kvantum.kvconfig`, preserving unrelated Kvantum settings.
Selecting the Qt Application Style remains the responsibility of the active Qt
platform integration; the scripts do not override it. Qt 6 Wayland clients use
`QT_QPA_PLATFORMTHEME=qt6ct` and `QT_WAYLAND_DECORATION=aura`, with the user
plugin directory included in `QT_PLUGIN_PATH`. The qt6ct Application Style is
`kvantum`; `QT_STYLE_OVERRIDE` is intentionally unset so it does not conflict
with qt6ct.

Before the first installation change, a snapshot of previous settings and
configuration, including the Kvantum theme and selection and the decoration
plugin, is stored in `~/.local/state/gnome-aura-theme/`. `rollback.sh` restores
that snapshot.
GTK/libadwaita and Qt applications and GNOME Shell may require a restart or
re-login to refresh the theme.
