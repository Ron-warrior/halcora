# packages — thin wrappers, no compilation

One directory per package, each a `PKGBUILD`. The rule for almost every one of
them: **download an upstream tree at a pinned commit, install its files, compile
nothing.** The cursor package is the exception: it rasterises SVGs with
`rsvg-convert` and packs them with `xcursorgen`.

## Status

All eleven packages were built by the `ISO` workflow in CI on 2026-12-27 (run
16, commit `e13c4f4`, both tiers), and ten of them are installed in the published
prealpha images — everything except `halcora-branding`. **None has been booted
or tried on a real Plasma desktop.** "Built" here means `makepkg` produced a
package in the privileged container; it does not mean the theme looks right.

## The set

- `halcora-lookandfeel-win` — wraps `Fluent-kde` (`44794f2`): its Plasma
  desktop theme, Aurorae decoration, Kvantum style and wallpapers, installed as
  the Global Theme `org.halcora.lookandfeel.win`. Removes `ColorScheme=` and
  `cursorTheme=` from the theme's `contents/defaults`, points the decoration and
  desktop theme at `HalcoraHyperOS`, and depends on `halcora-icons-fluent` and
  `halcora-theme-hyperos`.
- `halcora-lookandfeel-macos` — wraps `WhiteSur-kde` (`cf4df59`) the same way,
  installed as `org.halcora.lookandfeel.macos`. Keeps WhiteSur's window
  decoration (buttons on the left), points the desktop theme at
  `HalcoraHyperOS`, and depends on `halcora-icons-whitesur` and
  `halcora-theme-hyperos`.
- `halcora-icons-fluent` — Fluent's icon theme, so the Windows layout's Global
  Theme stops naming an icon theme that does not exist (`Theme=Fluent-dark` in
  its `contents/defaults`). Upstream's installer builds three visible themes on
  top of hidden `.Fluent*-base` directories joined by relative symlinks; `cp -a`
  preserves those.
- `halcora-icons-whitesur` — the same for the macOS layout
  (`Theme=WhiteSur-dark`). It passes upstream's `-p` flag unconditionally, which
  swaps its Apple-logo icon for the KDE Plasma one — without it the tree contains
  Apple's mark. `docs/LEGAL.md` treats that flag as load-bearing, not cosmetic.
- `halcora-cursors-whitesur` — WhiteSur's cursor theme (GPL-3.0). Upstream has no
  install script, only a `build.sh` that rasterises SVGs with `rsvg-convert` and
  packs them with `xcursorgen`. Upstream's script is reimplemented rather than
  called, because it clones an unpinned helper repository and `sudo`-installs
  missing tools. Raster cursors at four sizes are built; the unpinned "scalable"
  set is not.
- `halcora-theme-hyperos` — the palette and the parts of the surface that exist:
  two hand-authored colour schemes (light and dark, a first approximation of
  HyperOS, not device-sampled — each file says so), an Aurorae window decoration
  recoloured from Fluent's using literals read from upstream's SVGs, a Kvantum
  config recoloured from its `GeneralColors`, and a Plasma style recolour that
  decompresses Fluent's `.svgz` files and remaps colour literals. The Plasma
  style **self-verifies**: if no file matched the map, it is skipped with a
  build-log note rather than shipped in Fluent's colours. The map has not been
  verified against a real build log yet. Upstream's Kvantum `.svg` greys are
  still in place, so Qt widget shapes keep Fluent's shading.
- `halcora-defaults` — `/etc/skel/.config/kdeglobals` with two keys and no more:
  the HyperOS colour scheme (`HalcoraHyperOSLight`, because the layout packages
  carry no palette) and double-click, stated explicitly because it is the first
  thing a Windows user notices going wrong. A bigger skel is a bigger thing to
  keep in step with Plasma.
- `halcora-layout` — installs `scripts/halcora-layout` to `/usr/bin`, and
  depends on both layout packages, `plasma-workspace` and `qt6-tools`. Its
  launcher entry is deliberately absent until the first-run wizard can offer it,
  because an icon that prints to a terminal nobody opened is not a feature.
- `halcora-first-run` — one dialog at first login: Windows layout or macOS
  layout, then an offer to open Xiaomi's page for MiSans. Writes a marker before
  asking, because being asked again at every login is worse than a question that
  was skipped. In `/etc/skel/.config/autostart`, so it is per account and the
  user can delete it. Depends on `kdialog`, `halcora-layout` and `xdg-utils`.
- `halcora-migrate` — `/usr/bin/halcora-migrate`: copies Documents, Desktop,
  Downloads, Pictures, Music and Videos from a Windows profile into
  `~/Imported from Windows`. ADR-10's rules are the whole design: mount
  read-only, refuse a volume Windows did not shut down cleanly, never write to
  the Windows side. Command line only; no installer integration; never run.
- `halcora-branding` — **written and built in CI, not in the image.** `/etc/os-release`
  override, a Calamares branding directory with a placeholder mark, two authored
  vector wallpapers (also installed as a Plasma wallpaper package), and the
  store's featured listing (`/usr/share/halcora/featured.json` and
  `/etc/xdg/featuredurlrc`). Excluded from the image on purpose: installing it
  would replace `/etc/os-release` and ship branding before the first boot test.
  Its Calamares files are inert; Halcora no longer uses Calamares (ADR-17).

There is no `halcora-fonts` package: Inter is the Arch package `inter-font`
(OFL-1.1), already in both package lists. MiSans is never packaged.

## The pinning convention

`source=` names an upstream tree at a **commit**, never a branch or a tag.
`scripts/fetch-themes.sh` prints the current HEAD of each upstream so a version
bump is a copy-paste, and `pkgver` carries the date and short commit so the
built package says what it actually contains.

Two forms are allowed, and the difference is the checksum:

- **git source** — `name::git+https://…/repo.git#commit=<sha>`, with
  `sha256sums=('SKIP')`. Reproducible because the commit is pinned, and no
  checksum is required.
- **archive source** — `https://…/repo/archive/<sha>.tar.gz`, with a real
  `sha256sums` entry. Lighter to download. Use this once a checksum has actually
  been computed by a machine that can compute one.

The upstream wrappers use the git form for now (ADR-15).

## Package ids are a contract

`scripts/halcora-layout` asks for `org.halcora.lookandfeel.win` and
`org.halcora.lookandfeel.macos`. Those ids have to exist, or the switcher does
nothing. The check workflow therefore fails when a layout id in the switcher is
produced by no package, because that mistake is invisible until a user runs the
command.

The layout packages rename upstream's Global Theme to our id rather than exposing
`com.github.vinceliuice.…` directly. That is the point of the wrapper: the layout
is ours, the theme providing it is replaceable.

## What a layout package deliberately does not own

- **The palette.** `ColorScheme=` is removed from the theme's `contents/defaults`
  (docs/DESIGN.md: the palette lives only in `halcora-theme-hyperos`). Otherwise
  switching layout would also switch light/dark.
- **Cursors.** `cursorTheme=` is removed; the cursor set ships separately as
  `halcora-cursors-whitesur`, and neither Global Theme names it.
- **Colour schemes.** Upstream's `.colors` files are not installed, for the same
  reason as the palette.
- **Icons** are separate packages (`halcora-icons-fluent`,
  `halcora-icons-whitesur`) that the layout packages depend on, so the icon
  theme line in each Global Theme resolves to something real.

## Build

`build.sh` builds every package into a local pacman repository: it runs
`makepkg` per directory and then `repo-add`, producing `packages/repo` with
`halcora.db` and `halcora.files` in it.

    sudo pacman -S --needed base-devel
    ./packages/build.sh

It must not run as root, because `makepkg` refuses to and the layout packages
depend on that refusal — upstream's installers write to `/usr/share` when they
think they are root. CI runs the same script as a `builder` user with
`NODEPS=1` (the `halcora-*` dependencies are packages in the same run and cannot
be installed yet) and builds into `/tmp/halcora-repo`, which `iso/build.sh` then
consumes through `HALCORA_REPO`.

For an existing desktop, `install-existing-plasma.sh` builds and installs the
seven desktop-facing packages (theme, both icon themes, cursors, both layouts,
switcher) without branding, defaults, first-run or migrate:

    bash packages/install-existing-plasma.sh win     # or: macos

## What has not been done

No package has been booted in an image or run on a real Plasma desktop. The
Plasma style recolour map has not been checked against a build log. The
Kvantum `.svg` shapes are Fluent's. The cursor build passed `makepkg` in CI,
but nobody has looked at the cursors. `halcora-migrate` has never run against a
real NTFS volume. `halcora-branding` has never been installed. `docs/TASKS.md`
TASK-4 and TASK-6 track the remaining work.
