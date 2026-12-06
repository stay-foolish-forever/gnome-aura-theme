# Contributing

## Prerequisites

Static theme assembly uses standard Unix file tools and
`glib-compile-resources` (`libglib2.0-dev-bin` on Ubuntu) for GDM, with no Sass
or Yaru dependency. Install the GNOME development tools needed for runtime CSS
and visual tests. The complete build also requires CMake, a C++ compiler,
`qt6-base-private-dev`, `qt6-wayland-private-dev`, and `qt6-svg-dev` for the
Qt 6 Wayland decoration plugin.

## Development commands

```bash
./scripts/build.sh
./scripts/build-decorations.sh
./scripts/package.sh 0.1.0
./scripts/install.sh
./scripts/install.sh --libadwaita
./scripts/install.sh --kvantum
./scripts/install.sh --icons
./scripts/install-gdm.sh
./scripts/apply.sh
./scripts/apply.sh --kvantum
./scripts/apply.sh --icons
./scripts/rollback.sh --check
./scripts/rollback.sh
./scripts/uninstall.sh
./scripts/uninstall.sh --libadwaita
./scripts/uninstall.sh --kvantum
./scripts/uninstall.sh --icons
./scripts/uninstall-gdm.sh
```

Equivalent `make` targets, including `make clean`, are available when `make` is
installed. `make package VERSION=0.1.0` creates an installable archive under
`release/`. The Build workflow checks complete builds and release packaging on
pushes to `main` and pull requests. Pushing a `v*` tag runs the Release workflow,
which uploads the archive and checksum to GitHub Releases.

`./scripts/install.sh --libadwaita` explicitly replaces the user GTK 4
stylesheet after creating a backup. Do not run it against a configuration you
have not reviewed.

## Source conventions

The Shell and GTK targets under `src/main/` are complete standalone stylesheets
with local assets. The libadwaita user stylesheet must remain limited to colors
and window corner/border overrides. Do not add Yaru imports, runtime resource
dependencies, or build-time copies from
system themes. Preserve the existing Yaru-derived geometry and layout;
Aura-specific changes should affect colors and named-color definitions only.
Apply palette changes consistently to all four GNOME/GTK targets, the GDM
resource manifest, login overrides and pad OSD styling, Kvantum, Aura-Icons,
and QAuraDecorations. Keep the 8px GDM corner overrides separate from the
desktop Shell stylesheet and preserve circular and pill-shaped controls. Keep Kvantum focused
on Qt Widgets and the decoration plugin focused on native Qt 6 Wayland frames
rather than KDE desktop configuration. Preserve Colloid action and status
geometry, Yaru application brand colors, and Yaru folder shading when adjusting
the icon palette. Preserve the upstream decoration window behavior when
changing Aura colors or geometry.
Browser-specific themes are outside the scope of this project.

Do not commit files generated under `dist/` or `release/`.

Before submitting a visual change, test GNOME Shell, a GTK 3 application, a
GTK 4 application, and a libadwaita application separately. For GDM changes,
inspect the compiled resource and test installation and restoration with
`DESTDIR`; also check the actual login screen when making visual changes. For Kvantum
changes, also validate the INI configuration and SVG XML and test a Qt Widgets
application with each available Qt major version; Qt Quick/QML coverage does
not substitute for this check. For icon changes, validate every SVG and theme
symlink, then check GTK and Qt applications, including standard dialog buttons
and high-DPI rendering. For decoration changes, build and test a native
Qt 6 Wayland window, including focus, buttons, moving, resizing, maximized and
tiled states. Record the tested GNOME Shell, Kvantum, and Qt versions with the
change, and rebuild the plugin after Qt updates because it uses private APIs.
