# packages — thin wrappers, no compilation

One directory per package, each a `PKGBUILD`. The rule for almost every one of
them: **download an upstream tree at a pinned commit, install its files, compile
nothing.** The cursor package is the exception: it rasterises SVGs with
`rsvg-convert` and packs them with `xcursorgen`.

## Status

All eleven packages are built by the `ISO` workflow in CI, and in the image
built from `831c504` **all eleven are installed**, including
`halcora-branding`; that image was installed and booted in QEMU/KVM on BIOS
and UEFI/OVMF (full) and UEFI/OVMF (lite). Later changes on `main` (the
complete Plasma style recolour, the macOS layout, the Windows clock fix, the
wired-up Windows importer launcher and the named UEFI boot entry) are built in
CI; proofs for them, when run, are recorded in `docs/boot-proof/README.md`.
**No package has been tried on a real Plasma desktop or real hardware.**
"Built" means `makepkg` produced a package in the privileged container; the
boot proofs are what show it looked right.

## The set

- `halcora-lookandfeel-win` — wraps `Fluent-kde` (`44794f2`): its Plasma
  desktop theme, Aurorae decoration, Kvantum style and wallpapers, installed as
  the Global Theme `org.halcora.lookandfeel.win`. Removes `ColorScheme=` and
  `cursorTheme=` from the theme's `contents/defaults`, points the decoration and
  desktop theme at `HalcoraHyperOS`, changes upstream's dark widget style to the
  light `widgetStyle=kvantum`, and depends on `halcora-icons-fluent` and
  `halcora-theme-hyperos` (which pulls in `kvantum`). The `name=` rewrite uses
  `scripts/rewrite-lookandfeel-defaults`, scoped to `[plasmarc][Theme]`.
- `halcora-lookandfeel-macos` — wraps `WhiteSur-kde` (`cf4df59`) the same way,
  installed as `org.halcora.lookandfeel.macos`. Keeps WhiteSur's window
  decoration (traffic-light buttons on the left), points the desktop theme at
  `HalcoraHyperOS`, uses the same section-scoped `name=` helper and the light
  Kvantum widget style, and depends on `halcora-icons-whitesur` and
  `halcora-theme-hyperos`. WhiteSur's own Plasma 5 layout script is replaced
  with `halcora-macos-layout.js` (Plasma 6 serialized layout: top bar with
  launcher, Global Menu, tray and clock; centred bottom dock with icons-only
  task manager), and `layoutdefaults` plus `scripts/halcora-layout` set
  `ButtonsOnLeft=XIA` so Plasma 6.8 puts the buttons on the left.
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
  theme built from recoloured light and dark configs and SVGs, a global
  `/etc/xdg/Kvantum/kvantum.kvconfig` selecting `HalcoraHyperOS`, and a complete
  Plasma style recolour. It depends on `kvantum`. The map was checked against
  the pinned Fluent-kde tree: all 120 `.svgz` files change and Halcora's accent
  blue is in 85 of them; the build fails if the file count, the changed count
  or any mapped Breeze literal stops matching. Upstream's Kvantum `.svg`
  greys are still in place, so Qt widget shapes keep Fluent's shading.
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
  user can delete it. Depends on `kdialog`, `halcora-layout` and `xdg-utils`. It
  showed its dialog and applied the Windows layout in the first QEMU boot.
- `halcora-migrate` — `/usr/bin/halcora-migrate`: copies Documents, Desktop,
  Downloads, Pictures, Music and Videos from a Windows profile into
  `~/Imported from Windows`. ADR-10's rules are the whole design: mount
  read-only, refuse a volume Windows did not shut down cleanly (checked with
  `ntfsinfo` volume flags), never write to the Windows side. Wired into the
  app menu as **Import Files from Windows** (`halcora-import` opens Konsole and
  runs the helper through sudo or pkexec; the live polkit rule allows
  `/usr/bin/halcora-migrate` for `live`). The volume checks were exercised
  against `mkntfs` images; the read-only copy from a real Windows disk is
  still untested.
- `halcora-branding` — installed in the image. `/etc/os-release` override, a
  Calamares branding directory with a placeholder mark, two authored vector
  wallpapers (also packed as a Plasma wallpaper package), and the store's
  featured listing (`/usr/share/halcora/featured.json` and
  `/usr/share/discover/featuredurlrc` — the path Discover actually reads, not
  `/etc/xdg`). The Calamares files are inert; Halcora no longer uses Calamares
  (ADR-17). archiso appends `IMAGE_ID` and `IMAGE_VERSION` to `/etc/os-release`
  at build time; not yet checked in a boot with branding. The stock Desktop
  background after the first 2026.12.30 boot was plain white because that image
  predated branding; the rebuilt image adds the wallpapers, but automatic
  selection and the wallpaper package metadata are unverified. The store listing
  has not been loaded in Discover.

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
is ours, the theme providing it is replaceable. They rewrite only the
`[plasmarc][Theme] name=` line with `scripts/rewrite-lookandfeel-defaults`;
`Check` exercises that helper against decoy `name=` lines and failure cases.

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
- **Kvantum itself** is an Arch package pulled in by `halcora-theme-hyperos`, not
  an optional add-on of the layout packages.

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
consumes through `HALCORA_REPO`. All eleven packages are appended to the image
list, including `halcora-branding`.

For an existing desktop, `install-existing-plasma.sh` builds and installs the
seven desktop-facing packages (theme, both icon themes, cursors, both layouts,
switcher) without branding, defaults, first-run or migrate:

    bash packages/install-existing-plasma.sh win     # or: macos

## What has not been done

The rebuilt image with branding, Kvantum and the new theme rewrites has not been
booted; the booted 2026.12.30 image predated them. The Plasma style map was
checked against the pinned source tree, not a real CI build log and not on
screen. Kvantum widgets, the Plasma style recolour, the macOS layout and the
cursors have not been looked at on a desktop. `halcora-branding` has not been
installed in a booted image, and the store listing has not been loaded in
Discover. `halcora-migrate` has never run against a real NTFS volume.
`install-existing-plasma.sh` itself has never run. `docs/TASKS.md` TASK-4 and
TASK-6 track the remaining work.
