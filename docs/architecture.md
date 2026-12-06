# Architecture

## Standalone theme

Aura is a self-contained GNOME Shell, GDM, GTK, Kvantum, and icon theme. Its GNOME/GTK
geometry and widget styling are derived from Yaru 26.04.5.1ubuntu, while its
colors and recolored assets use the Aura palette. The Yaru-derived sources are
maintained directly as Aura stylesheets, not imported or overlaid at build
time. The Kvantum configuration and SVG element atlas are derived from
KvGnomeDark and adapted to Aura's palette and control metrics. The Qt 6
Wayland decoration plugin is derived from Qt's Adwaita decoration and applies
Aura colors, opaque 1px active/inactive borders, and 8px top-frame corners to
client-side title bars and frames. It does not clip application content to
round the bottom corners.

Each desktop theme target owns a complete CSS file and all resources referenced
by that file. GTK uses relative `assets/` paths, and GNOME Shell resource URLs
have been rewritten to local paths. The optional libadwaita user stylesheet is
the exception: it contains named colors, color variables, an 8px window corner
radius override, and 1px active/inactive window border overrides, with no other
geometry, widget rules, or assets, so libadwaita otherwise retains its native
layout. The GDM target compiles the
same complete Shell stylesheet and assets into a GResource, exposing both
`gnome-shell.css` and the `gdm.css` name used by the login screen. The GDM
stylesheet appends login-specific overrides that use an 8px radius for user and
authentication entries, modal dialogs, notifications, and Web login panels;
circular and pill-shaped controls retain their geometry. Its resource manifest,
overrides, and pad OSD stylesheet are maintained under `src/gdm/`; it has no
runtime dependency on Yaru or another installed theme.

The Kvantum target contains a complete `.kvconfig` and matching SVG atlas. It
covers Qt Widgets states without depending on a system Kvantum theme. It does
not install KDE color schemes, Plasma or KWin themes, or Qt Quick/QML styles.
The Aura-Icons target combines Yaru applications, places, MIME types, devices,
categories, and emblems with Colloid actions and status resources. It preserves
Yaru application brand colors and Colloid geometry, recolors Yaru folders to
Aura purple, and uses Aura semantic colors for actions and status. Resources
needed only by internal symbolic links remain unindexed. Its fixed palette
does not follow KDE color schemes.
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
├── COPYING.GPL-3.0
├── COPYING.LGPL-2.1
├── COPYING.Aura
├── COPYRIGHT.Kvantum
├── COPYING.Kvantum
├── COPYRIGHT.QAuraDecorations
├── COPYING.QAuraDecorations
├── COPYRIGHT.Colloid
├── COPYING.Colloid
├── gdm/
│   ├── gnome-shell-theme.gresource.xml
│   ├── gdm-overrides.css
│   └── pad-osd.css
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
    ├── kvantum/
    │   ├── Aura.kvconfig
    │   └── Aura.svg
    └── icons/
        ├── index.theme
        ├── actions/          # Colloid actions and symbolic links
        ├── status/           # Colloid status and symbolic links
        ├── 16x16/            # Yaru applications, places, and related assets
        ├── 24x24/
        ├── 256x256/
        ├── ...               # Other fixed sizes and @2x variants
        └── scalable/         # Yaru scalable applications and places
```

The stylesheets are plain CSS rather than SCSS. GTK 3 uses GTK-specific
functions such as `alpha()`, and GTK 4 uses modern relative color syntax that
the project's former `sassc` compiler cannot parse. The build therefore copies
these standalone sources without transforming them.

`COPYRIGHT.Yaru` preserves the upstream notices for Yaru-derived CSS and assets.
Original project code remains under the project license; Yaru-derived portions
retain their upstream licenses. `COPYING.GPL-3.0` and `COPYING.LGPL-2.1`
provide the complete license texts referenced by the Yaru CSS notices and are
included with the Aura and GDM builds. `COPYING.Aura` preserves Dalton
Menezes's upstream MIT copyright and license for the Aura palette and is
included with every build target. The standalone libadwaita build also includes
the original project's `LICENSE`.

`COPYRIGHT.Kvantum` and `COPYING.Kvantum` similarly preserve the notices and
GPL-3.0+ terms for Kvantum-derived files. `COPYRIGHT.QAuraDecorations` and
`COPYING.QAuraDecorations` preserve the Qt notices and LGPL-3.0-only terms for
the decoration plugin; `COPYING.GPL-3.0` supplies the GPL text incorporated by
LGPL-3.0. `COPYRIGHT.Colloid` records both upstream sources and the Aura hybrid
modifications; `COPYING.Colloid` preserves the Colloid GPL-3.0 terms, while
`COPYRIGHT.Yaru` is also included in the icon build for the Yaru resources.

## Build

`scripts/build.sh` uses standard file operations and
`glib-compile-resources`. It recreates `dist/Aura`, `dist/libadwaita`,
`dist/Kvantum/Aura`, `dist/icons/Aura-Icons`, and `dist/GDM/Aura`, copies the
standalone targets and their required assets, compiles the GDM resource, and
adds theme metadata and copyright notices. It neither reads installed themes
nor requires Sass or Kvantum at build time.
`scripts/build-decorations.sh` separately configures and compiles the Qt 6
plugin with CMake, then installs it into `dist/QAuraDecorations`. The top-level
`make build` runs both steps. The decoration build requires the Qt private
development packages and is tied to the Qt build used at compile time.
`scripts/package.sh <version>` rebuilds the static targets and creates
`release/gnome-aura-theme-<version>.tar.xz` plus a SHA-256 checksum. The archive
contains the static `dist/` targets, installation scripts, documentation, and
complete source tree for building the decoration plugin locally. It deliberately
excludes the version-specific `libaura.so` binary. The Build workflow validates
this packaging step, and the Release workflow publishes the archive for `v*`
tags.

```text
dist/
├── Aura/
│   ├── index.theme
│   ├── COPYRIGHT.Yaru
│   ├── COPYING.GPL-3.0
│   ├── COPYING.LGPL-2.1
│   ├── COPYING.Aura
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
│   ├── gtk.css
│   ├── LICENSE
│   └── COPYING.Aura
├── Kvantum/
│   └── Aura/
│       ├── Aura.kvconfig
│       ├── Aura.svg
│       ├── COPYRIGHT.Kvantum
│       ├── COPYING.Kvantum
│       └── COPYING.Aura
├── icons/
│   └── Aura-Icons/
│       ├── index.theme
│       ├── actions/, status/, fixed-size/, scalable/
│       ├── COPYRIGHT.Colloid
│       ├── COPYING.Colloid
│       ├── COPYRIGHT.Yaru
│       └── COPYING.Aura
├── GDM/
│   └── Aura/
│       ├── gnome-shell-theme.gresource
│       ├── COPYRIGHT.Yaru
│       ├── COPYING.GPL-3.0
│       ├── COPYING.LGPL-2.1
│       └── COPYING.Aura
└── QAuraDecorations/
    ├── wayland-decoration-client/
    │   └── libaura.so
    ├── COPYRIGHT.QAuraDecorations
    ├── COPYING.QAuraDecorations
    ├── COPYING.GPL-3.0
    └── COPYING.Aura
```

## Installation

The installer copies `dist/Aura` to `~/.local/share/themes/Aura`. With the
explicit `--libadwaita` option, it also installs the libadwaita `gtk.css` under
`~/.config/gtk-4.0/`. With `--kvantum`, it installs the theme under
`~/.config/Kvantum/Aura/` and the decoration plugin under
`~/.local/lib/qt6/plugins/wayland-decoration-client/`. Decoration copyright and
license notices are installed under `~/.local/share/doc/QAuraDecorations/`.
With `--icons`, it
installs `dist/icons/Aura-Icons` under `~/.local/share/icons/Aura-Icons`.
The options may be combined. Installation and activation remain separate.

`scripts/install-gdm.sh` is intentionally separate from the user installer. It
installs the compiled resource under `/usr/share/gnome-shell/theme/Aura/`,
registers and selects it in the `gdm-theme.gresource` alternatives group, and
records the previous selection in `/var/lib/gnome-aura-theme/`.
`scripts/uninstall-gdm.sh` removes the Aura alternative and restores that saved
selection when it is still registered. Both scripts request root privileges
when necessary and support `DESTDIR` for staged installation and testing. They
do not restart GDM automatically.

`scripts/apply.sh --icons` selects Aura-Icons in GNOME and sets only
`icon_theme` in qt5ct/qt6ct, preserving their other settings.
`scripts/apply.sh --kvantum` applies the GNOME settings and selects Aura in
`~/.config/Kvantum/kvantum.kvconfig`, preserving unrelated Kvantum settings.
Selecting the Qt Application Style remains the responsibility of the active Qt
platform integration; the scripts do not override it. Qt 6 Wayland clients use
`QT_QPA_PLATFORMTHEME=qt6ct` and `QT_WAYLAND_DECORATION=aura`, with the user
plugin directory included in `QT_PLUGIN_PATH`. The qt6ct Application Style is
`kvantum`; `QT_STYLE_OVERRIDE` is intentionally unset so it does not conflict
with qt6ct.

Before the first user-level installation change, a snapshot of previous settings and
configuration, including the Kvantum theme and selection, icon theme, GNOME
icon selection, qt5ct/qt6ct icon configuration, and the decoration plugin and
license notices, is stored in `~/.local/state/gnome-aura-theme/`. `rollback.sh`
restores that
snapshot; the system-level GDM selection uses its own state and uninstall
script instead.
GTK/libadwaita and Qt applications and GNOME Shell may require a restart or
re-login to refresh the theme.
