# Architecture

## Standalone theme

Aura is a self-contained GNOME Shell and GTK theme. Its geometry and widget
styling are derived from Yaru 26.04.5.1ubuntu, while its colors and recolored
assets use the Aura palette. The Yaru-derived sources are maintained directly
as Aura stylesheets, not imported or overlaid at build time.

Each desktop theme target owns a complete CSS file and all resources referenced
by that file. GTK uses relative `assets/` paths, and GNOME Shell resource URLs
have been rewritten to local paths. The optional libadwaita user stylesheet is
the exception: it contains named colors, color variables, and an 8px window
corner radius override, with no other geometry, widget rules, or assets, so
libadwaita otherwise retains its native layout.

Do not add Yaru imports, resource-URI dependencies, or build-time copies from
system themes. Preserve Yaru-derived dimensions, spacing, typography, radii,
shadows, and other geometry when changing Aura colors.

## Source layout

```text
src/
├── index.theme
├── COPYRIGHT.Yaru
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
    └── libadwaita/
        └── gtk.css
```

The stylesheets are plain CSS rather than SCSS. GTK 3 uses GTK-specific
functions such as `alpha()`, and GTK 4 uses modern relative color syntax that
the project's former `sassc` compiler cannot parse. The build therefore copies
these standalone sources without transforming them.

`COPYRIGHT.Yaru` preserves the upstream notices for Yaru-derived CSS and assets.
Original project code remains under the project license; Yaru-derived portions
retain their upstream licenses.

## Build

`scripts/build.sh` uses only standard file operations. It recreates `dist/Aura`
and `dist/libadwaita`, copies the standalone targets, their required assets,
and the color-only libadwaita stylesheet, and adds theme metadata and copyright
notices. It neither reads installed themes nor requires Sass.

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
└── libadwaita/
    └── gtk.css
```

## Installation

The installer copies `dist/Aura` to `~/.local/share/themes/Aura`. With the
explicit `--libadwaita` option, it also installs the color-only `gtk.css` under
`~/.config/gtk-4.0/`. Installation and activation remain separate.

Before the first installation change, a snapshot of previous settings and
configuration is stored in `~/.local/state/gnome-aura-theme/`. `rollback.sh`
restores that snapshot. GTK/libadwaita applications and GNOME Shell may require
a restart or re-login to refresh the theme.
