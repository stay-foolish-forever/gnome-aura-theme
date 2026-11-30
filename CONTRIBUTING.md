# Contributing

## Prerequisites

The build uses standard Unix file tools and has no Sass or Yaru dependency.
Install the GNOME development tools needed for runtime CSS and visual tests.

## Development commands

```bash
./scripts/build.sh
./scripts/install.sh
./scripts/install.sh --libadwaita
./scripts/apply.sh
./scripts/rollback.sh --check
./scripts/rollback.sh
./scripts/uninstall.sh
./scripts/uninstall.sh --libadwaita
```

Equivalent `make` targets, including `make clean`, are available when `make` is
installed.

`./scripts/install.sh --libadwaita` explicitly replaces the user GTK 4
stylesheet after creating a backup. Do not run it against a configuration you
have not reviewed.

## Source conventions

The Shell and GTK targets under `src/main/` are complete standalone stylesheets
with local assets. The libadwaita user stylesheet must remain color-only. Do not
add Yaru imports, runtime resource dependencies, or build-time copies from
system themes. Preserve the existing Yaru-derived geometry and layout;
Aura-specific changes should affect colors and named-color definitions only.
Apply palette changes consistently to all four desktop targets. Browser-specific
themes are outside the scope of this project.

Do not commit files generated under `dist/` or `release/`.

Before submitting a visual change, test GNOME Shell, a GTK 3 application, a
GTK 4 application, and a libadwaita application separately. Record the tested
GNOME Shell version with the change.
