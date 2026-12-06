# GNOME Aura Theme

An unofficial GNOME Shell, GDM, GTK, Kvantum, Aura-Icons icon theme, and Qt Wayland decoration theme based on the [Aura color palette](https://github.com/daltonmenezes/aura-theme).

## Screenshot

![Aura on the GNOME desktop with Nautilus, GNOME Control Center, and Qt6 Configuration Tool](assets/screenshots/desktop.png)

Nautilus, GNOME Control Center, and Qt6 Configuration Tool on GNOME with Aura,
Aura-Icons, Kvantum, and QAuraDecorations.

## Scope

The initial development target is GNOME Shell 50.1, with separate outputs for:

- GNOME Shell
- GDM login screen on Debian/Ubuntu systems using `update-alternatives`
- GTK 3
- GTK 4
- libadwaita
- Kvantum for Qt Widgets applications
- Aura-Icons for GTK and Qt applications
- QAuraDecorations for Qt 6 Wayland client-side title bars and window frames

GTK 2, Qt 5 decorations, Flatpak decoration runtimes, KDE Plasma/KWin
decorations, and desktop-specific Qt Quick/QML themes are intentionally outside
the initial scope.

Aura is a self-contained theme whose widget geometry and styling are derived
from Ubuntu's Yaru-dark theme. Dimensions, header bar heights, spacing,
typography, and shadows retain their Yaru values, while colors and recolored
assets use the Aura palette. Window decorations, panel buttons, app icon
backgrounds, popup menus, and quick settings use an 8px corner radius. The source tree contains complete
standalone CSS and every required asset; neither building nor using Aura
requires Yaru to be installed.

## Included

- Standalone GNOME Shell styling with Yaru geometry and Aura colors
- A compiled GDM resource using the same Aura login and authentication styling
- Standalone GTK 3 and GTK 4 stylesheets with Yaru geometry, Aura colors, and 1px active/inactive window borders
- libadwaita named colors, an 8px window corner radius, and matching window borders, without other custom widget sizing or layout
- Locally bundled, recolored SVG and PNG assets
- Kvantum colors, widget geometry, and interaction states derived from the
  GNOME-like KvGnomeDark theme and adapted to Aura
- A standalone Aura-Icons icon theme combining Yaru applications and places,
  Colloid actions and status icons, and Aura accent and semantic colors
- Qt 6 Wayland title bars and frames with Aura colors, 8px top corners, and
  the upstream Adwaita decoration window behavior

The initial compatibility target is GNOME Shell 50.1, GTK 3.24, GTK 4.22, and
libadwaita 1.9. The Kvantum target supports Qt Widgets applications through a
Kvantum style plugin installed for their Qt major version. QAuraDecorations
currently targets Qt 6.10.2 on Wayland and uses Qt private interfaces, so other
Qt builds may require a rebuild or source compatibility adjustments. Qt
Quick/QML and application-custom-drawn controls are not guaranteed to follow
Kvantum.

## Source layout

```text
.
├── src/
│   ├── index.theme            # Theme metadata copied into every build
│   ├── COPYRIGHT.Yaru         # Yaru copyright and license notices
│   ├── COPYING.GPL-3.0        # GNU GPL version 3 for Yaru and LGPL-3.0
│   ├── COPYING.LGPL-2.1       # GNU LGPL version 2.1 for Yaru Shell portions
│   ├── COPYING.Aura           # Upstream Aura palette MIT license
│   ├── COPYRIGHT.Kvantum      # Kvantum copyright and license notices
│   ├── COPYING.Kvantum        # GNU GPL version 3 for Kvantum-derived files
│   ├── COPYRIGHT.QAuraDecorations
│   ├── COPYING.QAuraDecorations
│   ├── COPYRIGHT.Colloid       # Colloid/Yaru provenance and Aura modifications
│   ├── COPYING.Colloid         # GNU GPL version 3 for Colloid-derived icons
│   ├── main/
│   │   ├── gnome-shell/       # Complete Shell CSS and local assets
│   │   ├── gtk-3.0/           # Complete GTK 3 CSS and local assets
│   │   ├── gtk-4.0/           # Complete GTK 4 CSS and local assets
│   │   ├── libadwaita/        # libadwaita colors and window radius
│   │   ├── kvantum/           # Aura.kvconfig and the Aura SVG element atlas
│   │   └── icons/             # Standalone Aura-Icons icon theme
│   ├── gdm/                   # GDM resources and login-specific overrides
│   └── wayland-decorations/   # CMake target and Aura Qt 6 decoration sources
├── scripts/
│   ├── build.sh               # Assemble theme targets and compile GDM resources
│   ├── build-decorations.sh   # Compile the Qt 6 Wayland decoration plugin
│   ├── package.sh             # Build and archive an installable release
│   ├── backup.sh              # Capture the user-level pre-installation state
│   ├── install.sh             # User-level installation
│   ├── install-gdm.sh         # System-level GDM installation
│   ├── apply.sh               # Select Aura and enable User Themes
│   ├── rollback.sh            # Validate or restore the saved user state
│   ├── uninstall.sh           # User-level removal
│   └── uninstall-gdm.sh       # Restore the previous system GDM theme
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

## Release archives

Each `v*` tag triggers the Release workflow, which builds and uploads
`gnome-aura-theme-<version>.tar.xz` and its SHA-256 checksum. The archive
contains the prebuilt GTK, Shell, GDM, libadwaita, Kvantum, and icon themes,
plus the installation scripts and complete source tree. After downloading both
files into the same directory, run:

```bash
VERSION=0.1.0
sha256sum -c "gnome-aura-theme-$VERSION.tar.xz.sha256"
tar -xf "gnome-aura-theme-$VERSION.tar.xz"
cd "gnome-aura-theme-$VERSION"
./scripts/install.sh --libadwaita --icons
./scripts/apply.sh --icons
```

To use Kvantum and QAuraDecorations, install the Qt build dependencies listed
below, then build the version-specific decoration plugin on the target machine:

```bash
./scripts/build-decorations.sh
./scripts/install.sh --kvantum
./scripts/apply.sh --kvantum
```

The release archive intentionally does not bundle `libaura.so`, because Qt
private interfaces tie that binary to a particular Qt build. The GDM resource is
prebuilt and can be installed with `./scripts/install-gdm.sh`.

## Development

Static theme assembly uses standard Unix file tools and
`glib-compile-resources` (`libglib2.0-dev-bin` on Ubuntu) for the GDM resource.
The complete build also compiles the Qt 6 decoration plugin and requires CMake,
a C++ compiler, `qt6-base-private-dev`, `qt6-wayland-private-dev`, and
`qt6-svg-dev`. Run:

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

Equivalent `make` targets are available when `make` is installed. Use
`make package VERSION=0.1.0` or `./scripts/package.sh 0.1.0` to build the
static targets and create an installable archive and checksum under `release/`.

Building writes only to `dist/`; it does not install or activate the theme.
The `install.sh` targets operate only in the current user's directories. The
libadwaita target additionally replaces `~/.config/gtk-4.0/gtk.css` with Aura
named colors, an 8px window corner radius, and 1px active/inactive window
borders, leaving libadwaita's other geometry and widget styling untouched. GDM has a separate system-level
installer described below.

Before the first user-level installation change, `backup.sh` records the previous GTK and
Shell theme selections, color scheme, User Themes state, and any existing Aura
or GTK 4 override files, any existing Aura Kvantum theme and selection, any
existing Aura-Icons icon theme, GNOME icon selection, qt5ct/qt6ct icon
configuration, and any existing Aura decoration plugin and license notices in
`~/.local/state/gnome-aura-theme`.
`apply.sh` selects Aura and enables User
Themes. `rollback.sh --check` validates the snapshot
without changing anything; `rollback.sh` restores the complete snapshot and
then consumes it. A newly installed User Themes extension may require re-login
before GNOME Shell can load it.

## GDM

The GDM target compiles the existing Aura Shell stylesheet and local assets
into `dist/GDM/Aura/gnome-shell-theme.gresource`. Its `gdm.css` adds 8px corner
overrides for login entries, authentication entries, modal dialogs,
notifications, and Web login panels without changing the desktop Shell theme.
Circular and pill-shaped controls remain unchanged. The build does not read or
copy an installed system theme. Install it with:

```bash
make build-themes
./scripts/install-gdm.sh
```

The installer requests root privileges through `sudo` when needed. It installs
the resource under `/usr/share/gnome-shell/theme/Aura/`, registers it with the
`gdm-theme.gresource` alternatives group used by Ubuntu, and selects Aura
without overwriting Yaru. The previous alternatives selection is saved under
`/var/lib/gnome-aura-theme/` and restored by:

```bash
./scripts/uninstall-gdm.sh
```

Equivalent `make install-gdm` and `make uninstall-gdm` targets are available.
The user-level `rollback.sh` snapshot does not include this system setting.
Restart GDM or reboot after installing or removing the theme; restarting GDM
closes the current graphical session. The scripts do not restart it
automatically. GDM wallpaper, logo, and authentication configuration remain
unchanged.

## Kvantum

Install Kvantum, including the style plugin appropriate for the Qt 5 and/or Qt
6 applications you use. Then run:

```bash
make build
./scripts/install.sh --kvantum
./scripts/apply.sh --kvantum
```

The install command also installs the base GTK and GNOME Shell theme. The apply
command selects Aura in `~/.config/Kvantum/kvantum.kvconfig` while preserving
other Kvantum settings, in addition to applying the GNOME settings. It does not
change KDE configuration or qt5ct/qt6ct settings.

Qt applications must also use the **Kvantum Application Style**. Select it in
qt5ct and/or qt6ct when those tools provide your Qt platform integration, then
restart the applications. Kvantum Manager can be used to select Aura instead of
editing its configuration through `apply.sh`. Avoid setting
`QT_STYLE_OVERRIDE` when qt6ct is responsible for selecting the style.

The theme affects Qt Widgets controls, including buttons, entries, menus, tabs,
item views, sliders, progress bars, and scrollbars. Kvantum alone does not theme
window manager title bars, GTK applications, or arbitrary custom QML controls.

## Aura-Icons

The optional icon theme combines Yaru application, folder, MIME, and device
icons with Colloid action and status icons. Yaru folders are recolored to the
Aura purple family, while application brand icons retain their original
colors. The Nautilus file-manager icon additionally uses an Aura-purple tab
while retaining its original gray body. All source assets are bundled, so neither building nor using the theme
requires Colloid or Yaru to be installed. Run:

```bash
make build-themes
./scripts/install.sh --icons
./scripts/apply.sh --icons
```

The apply command selects `Aura-Icons` in GNOME and sets `icon_theme` in
qt5ct/qt6ct while preserving their other settings. Restart applications after
changing the icon theme. The options can be combined, for example
`./scripts/apply.sh --kvantum --icons`.

The theme uses `#a277ff` for folder accents, `#edecee` for dark-surface action
icons, and Aura's success, error, and warning colors. Missing icons fall back through Yaru-dark, Yaru,
Adwaita, and hicolor. The `dialog-cancel` icon intentionally retains Colloid's
prohibition-sign design. Flatpak and Snap icon-theme exposure is configured
separately.

## Qt 6 Wayland decorations

`scripts/build-decorations.sh` builds `libaura.so` and
`scripts/install.sh --kvantum` installs it under
`~/.local/lib/qt6/plugins/wayland-decoration-client/`. Its copyright and
license notices are installed under `~/.local/share/doc/QAuraDecorations/`.
Configure the Qt 6 environment in `~/.config/environment.d/aura-qt.conf`
(replace the user name in the plugin path):

```ini
QT_QPA_PLATFORMTHEME=qt6ct
QT_WAYLAND_DECORATION=aura
QT_PLUGIN_PATH=/home/yourname/.local/lib/qt6/plugins
```

Using `environment.d` makes the variables available to GNOME-launched apps,
including sessions that do not read `~/.profile`. Log out and back in after
changing this file, then restart Qt applications. The scripts do not edit or
roll back environment changes in `~/.profile` or `~/.config/environment.d/`.
The decoration provides Aura title-bar colors, button states, opaque 1px
active/inactive borders, 8px top-frame corners, and the upstream moving,
resizing, and window-button behavior. Bottom
corners remain square because the plugin does not clip application content. It
is currently limited to native Qt 6 Wayland clients; Qt 5, X11/XWayland, and
Flatpak runtimes are outside this target. Qt private interfaces tie the plugin
to the Qt build used at compile time, so rebuild it after Qt updates.

## Palette

The palette follows [daltonmenezes/aura-theme](https://github.com/daltonmenezes/aura-theme).
Aura color values and named-color definitions are embedded directly in each
standalone target stylesheet, its Kvantum counterpart, Aura-Icons, and
QAuraDecorations.
Keep palette changes consistent across all eight targets without changing geometry
declarations.

## License

Original project code is available under the [MIT License](LICENSE).

The Aura palette originates from daltonmenezes/aura-theme, also distributed
under the MIT License. Its upstream copyright and complete MIT license text are
in `src/COPYING.Aura`, which is included in every built target. This project is
not affiliated with the upstream Aura Theme author. The standalone libadwaita
target also includes the original project's `LICENSE`.

The standalone CSS and assets contain Yaru-derived portions; those portions
retain their upstream copyrights and licenses rather than being relicensed
under MIT. See `src/COPYRIGHT.Yaru`, `src/COPYING.GPL-3.0`, and
`src/COPYING.LGPL-2.1`. The copyright record and both complete license texts
are included in the built Aura and GDM themes and installed with GDM. Yaru icon
assets retain the licenses recorded in `src/COPYRIGHT.Yaru`.

The Kvantum configuration and SVG elements are derived from Tsu Jan's
KvGnomeDark theme and retain their GPL-3.0+ license. See
`src/COPYRIGHT.Kvantum` and `src/COPYING.Kvantum`; both notices and the Aura
palette license are included in the built Kvantum theme.

Aura-Icons combines Colloid actions and status resources from Vince Liuice's
Colloid icon theme at commit `ceac6608ecd0e40025cbc2ebbd32bf0e0f4ebc6a` with
Yaru applications, places, MIME types, devices, categories, and emblems from
Yaru 26.04.5.1ubuntu. These resources retain their respective GPL-3.0 and
CC-BY-SA-4.0 or other upstream licenses. See `src/COPYRIGHT.Colloid`,
`src/COPYING.Colloid`, and `src/COPYRIGHT.Yaru`; all applicable notices and the
Aura palette license are included in the built icon theme.

The Qt Wayland decoration sources are derived from Qt 6.10's Adwaita decoration
plugin and distributed under LGPL-3.0-only. See
`src/COPYRIGHT.QAuraDecorations`, `src/COPYING.QAuraDecorations`, and
`src/COPYING.GPL-3.0`. The complete LGPL and GPL texts, copyright record, and
Aura palette license are included in the built decoration target and installed
under `~/.local/share/doc/QAuraDecorations/`.
