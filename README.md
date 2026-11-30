# GNOME Aura Theme

An unofficial GNOME Shell and GTK theme based on the [Aura color palette](https://github.com/daltonmenezes/aura-theme).

> **Project status:** first complete source implementation. All four targets
> build successfully and the GTK stylesheets pass their respective CSS parsers.
> Interactive visual coverage across individual applications is not yet fully
> validated.

## Scope

The initial development target is GNOME Shell 50.1, with separate outputs for:

- GNOME Shell
- GTK 3
- GTK 4
- libadwaita

GTK 2 and other desktops are intentionally outside the initial scope.

Aura is a self-contained theme whose widget geometry and styling are derived
from Ubuntu's Yaru-dark theme. Dimensions, header bar heights, spacing,
typography, and shadows retain their Yaru values, while colors and recolored
assets use the Aura palette. Window decorations, panel buttons, app icon
backgrounds, popup menus, and quick settings use an 8px corner radius. The source tree contains complete
standalone CSS and every required asset; neither building nor using Aura
requires Yaru to be installed.

## Included

- Standalone GNOME Shell styling with Yaru geometry and Aura colors
- Standalone GTK 3 and GTK 4 stylesheets with Yaru geometry and Aura colors
- libadwaita named colors and an 8px window corner radius, without other custom widget sizing or layout
- Locally bundled, recolored SVG and PNG assets

The initial compatibility target is GNOME Shell 50.1, GTK 3.24, GTK 4.22, and
libadwaita 1.9. Other versions may require compatibility adjustments.

## Source layout

```text
.
├── src/
│   ├── index.theme            # Theme metadata copied into every build
│   ├── COPYRIGHT.Yaru         # Upstream copyright and license notices
│   └── main/
│       ├── gnome-shell/       # Complete Shell CSS and local assets
│       ├── gtk-3.0/           # Complete GTK 3 CSS and local assets
│       ├── gtk-4.0/           # Complete GTK 4 CSS and local assets
│       └── libadwaita/        # libadwaita colors and window radius
├── scripts/
│   ├── build.sh               # Assemble all standalone targets into dist/
│   ├── backup.sh              # Capture the pre-installation state
│   ├── install.sh             # User-level installation
│   ├── apply.sh               # Select Aura and enable User Themes
│   ├── rollback.sh            # Validate or restore the saved state
│   └── uninstall.sh           # User-level removal
├── assets/screenshots/        # Project documentation screenshots
├── docs/                      # Architecture documentation
├── dist/                      # Generated themes; not committed
├── release/                   # Generated release archives; not committed
├── CONTRIBUTING.md
├── Makefile
├── .gitignore
├── LICENSE
└── README.md
```

See [docs/architecture.md](docs/architecture.md) for the build and installation
layouts and the rationale behind this structure.

## Development

The build uses only standard Unix file tools. Run:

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

Equivalent `make` targets are available when `make` is installed.

Building writes only to `dist/`; it does not install or activate the theme.
The install targets operate only in the current user's directories. The
libadwaita target additionally replaces `~/.config/gtk-4.0/gtk.css` with Aura
named colors and an 8px window corner radius, leaving libadwaita's other
geometry and widget styling untouched.

Before the first installation change, `backup.sh` records the previous GTK and
Shell theme selections, color scheme, User Themes state, and any existing Aura
or GTK 4 override files in `~/.local/state/gnome-aura-theme`. `apply.sh` selects
Aura and enables User Themes. `rollback.sh --check` validates the snapshot
without changing anything; `rollback.sh` restores the complete snapshot and
then consumes it. A newly installed User Themes extension may require re-login
before GNOME Shell can load it.

## Palette

The palette follows [daltonmenezes/aura-theme](https://github.com/daltonmenezes/aura-theme).
Aura color values and named-color definitions are embedded directly in each
standalone target stylesheet. Keep palette changes consistent across all four
targets without changing geometry declarations.

## License

Original project code is available under the [MIT License](LICENSE).

The Aura palette originates from daltonmenezes/aura-theme, also distributed
under the MIT License. This project is not affiliated with the upstream Aura
Theme author. The standalone CSS and assets contain Yaru-derived portions;
those portions retain their upstream copyrights and licenses rather than being
relicensed under MIT. See `src/COPYRIGHT.Yaru` and the notice in built themes.
