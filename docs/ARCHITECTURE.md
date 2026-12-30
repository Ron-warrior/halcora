# Architecture

Four layers. The rule is that we own as little as possible of layer 0, and every
piece of layer 3 must justify its existence against something that already works.

## Layer 0 — Upstream that we do not touch

- **Base system** — Arch Linux. Consumed, never forked.
- **Package manager** — pacman / makepkg. We add a repository; we do not change
  the tool.
- **Desktop shell** — KDE Plasma 6. We add packages; we do not write QML.
- **Live image** — archiso. Profile only, `mkarchiso` unmodified.
- **App store** — KDE Discover + Flatpak. Configuration only.
- **GPU detection** — `chwd`, when it is used. Not currently called at all: it is
  not in any pacman repository, the installer is offline, and ADR-16 records the
  three ways to resolve that. Until one is chosen, no driver is installed
  automatically.
- **Applications** — Dolphin, Kate, Firefox, Konsole and the rest. Shipped as
  they are.

**Taken back from upstream:** the installer. `halcora-install` is a shell script
over the Arch base tools, replacing Calamares (ADR-17).

## Layer 1 — Distribution configuration

Everything in `iso/` is an archiso profile delta. `iso/profile/` holds the naming,
boot modes and `file_permissions` (`profiledef.sh`) and the two package lists
(`packages-full.x86_64`, `packages-lite.x86_64`). `iso/overlay/` is the
`airootfs` overlay that drops files into the live system before packaging: the
`live` account (`sysusers.d`), SDDM autologin, the logind drop-in, the polkit
rule, the installer launcher and the installer itself, the live user's
`kdeglobals` and first-run autostart entry, and the **Install Halcora** desktop
entry. `iso/build.sh` creates the service symlinks, the NVIDIA UEFI boot entry,
the optional local `[halcora]` pacman repository, and calls `mkarchiso`.

Derived from the archiso `releng` profile. `mkarchiso` itself is never edited.

## Layer 2 — Packages we publish

Thin pacman packages. Almost none compile anything; each downloads an upstream
tree at a pinned commit and installs its files, or installs files that are
already in this repository. `halcora-cursors-whitesur` is the exception: it
rasterises SVGs with `rsvg-convert` and packs them with `xcursorgen`.

**Status:** all eleven recipes exist on `main` and were built by the ISO workflow
in CI on 2026-12-27 (run 16, `e13c4f4`). Ten are installed in the published
prealpha images; none has been booted or tried on a real desktop.

- `halcora-lookandfeel-win` — Windows layout, wrapping `Fluent-kde` (`44794f2`).
  Renamed to `org.halcora.lookandfeel.win` so the switcher names a layout, not
  an author.
- `halcora-lookandfeel-macos` — macOS layout, wrapping `WhiteSur-kde` (`cf4df59`).
  Renamed to `org.halcora.lookandfeel.macos`.
- `halcora-layout` — installs `scripts/halcora-layout`; depends on both layouts.
- `halcora-theme-hyperos` — the palette and the parts of the surface that exist:
  two colour schemes, a recoloured Aurorae decoration, a recoloured Kvantum
  config, and a Plasma style recolour that skips itself with a build-log note if
  no colour literal matched. The Kvantum SVG shapes are still Fluent's.
- `halcora-branding` — `os-release`, Calamares branding with a placeholder mark,
  two authored vector wallpapers (also a Plasma wallpaper package) and the
  store's featured listing. Built in CI, deliberately not in the image.
- `halcora-defaults` — `/etc/skel/.config/kdeglobals`: the HyperOS light palette
  and double-click.
- `halcora-icons-fluent`, `halcora-icons-whitesur` — the icon themes the two
  layouts' Global Themes name. `halcora-icons-whitesur` passes `-p`, which
  replaces Apple's logo icon with the KDE Plasma one.
- `halcora-cursors-whitesur` — the cursor theme; the one package that builds
  anything, without upstream's unpinned helper clone.
- `halcora-first-run` — asks once at first login which layout to use, then
  offers the MiSans page.
- `halcora-migrate` — the Windows import script.

## Layer 3 — Glue we actually write

This should stay small. If it grows past a few hundred lines outside
`halcora-theme-hyperos` and `halcora-migrate`, something is wrong.

- `scripts/halcora-layout` — the layout switcher. Two ids, one
  `plasma-apply-lookandfeel` call, one KWin reconfigure.
- `scripts/fetch-themes.sh` — resolves upstream commits so packages pin rather
  than track. Build-time only, never shipped.
- `iso/overlay/usr/local/bin/halcora-install` and `halcora-installer` — the
  installer and the Konsole/pkexec launcher around it (ADR-17). Partitions,
  unpacks the squashfs, creates the user, installs GRUB, removes live leftovers.
- `halcora-migrate` — a command-line script. Mounts the Windows volume
  **read-only**, refuses dirty volumes rather than forcing them (Fast Startup
  leaves them dirty and `ntfs3` has no fsck), copies user data from a fixed list
  of six folders, and defers browser profile import to the browsers' own
  first-run importers. No installer integration yet. No code is lifted from
  `migratepc` — what was borrowed is the read-only discipline, not its file
  lists.

## Deliberate absences

- **No custom compositor or shell.** Plasma's shell is already replaceable at
  the theme layer, which is where all three of our visual targets live.
- **No musl.** The NVIDIA proprietary userspace is glibc-only, and this project
  targets NVIDIA hardware. Closed by ADR-1.
- **No custom store.** Discover plus a featured-listing JSON is a curated store.
- **No Calamares.** The installer is ours (ADR-17).
- **No i18n.** English only.

## The test loop

- **Skin judgement** happens on bare metal, on the target machine. Blur-heavy
  UI in a VM on virtio-gpu misrepresents the design.
- **Image and installer** are tested in QEMU (`run_archiso -i`, or `mkosi vm`
  for quick rootfs iteration).
- **GPU-accelerated paths cannot be tested in the VM.** The i7-10700F has no
  integrated GPU, so passing the RTX 2060 through leaves the host with no
  display. Graphics is native-only.
