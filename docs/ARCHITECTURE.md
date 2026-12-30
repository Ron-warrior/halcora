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
in CI. All eleven are installed in images built from the current tree,
including `halcora-branding`. The 2026.12.30 images from `a44e8ef` booted live
in QEMU/KVM on BIOS (full and lite) and UEFI/OVMF (full): both layouts applied
with `halcora-layout`, the Plasma style recolour covers all 120 files and the
taskbar clock shows at 1280x800. The full ISO installed on UEFI/OVMF, created a
named `Halcora` NVRAM entry and the installed disk booted alone. The images
from `831c504` installed and rebooted on BIOS and UEFI/OVMF (full) and
UEFI/OVMF (lite) with `systemctl --failed` → `0 loaded units listed.` See
`docs/boot-proof/README.md`. Network, sound, Secure Boot and real hardware are
untested.

- `halcora-lookandfeel-win` — Windows layout, wrapping `Fluent-kde` (`44794f2`).
  Renamed to `org.halcora.lookandfeel.win` so the switcher names a layout, not
  an author.
- `halcora-lookandfeel-macos` — macOS layout, wrapping `WhiteSur-kde` (`cf4df59`).
  Renamed to `org.halcora.lookandfeel.macos`. Since `23a69cc` the layout is a
  Plasma 6 layout script (top bar with kickoff, app menu, tray and clock;
  bottom floating dock; left-side buttons from `layoutdefaults`), applied with
  `halcora-layout macos` in the `a44e8ef` live boot.
- `halcora-layout` — installs `scripts/halcora-layout`; depends on both layouts.
- `halcora-theme-hyperos` — the palette and the parts of the surface that exist:
  two colour schemes, a recoloured Aurorae decoration, recoloured light and dark
  Kvantum configs with a global `/etc/xdg/Kvantum/kvantum.kvconfig` selecting
  `HalcoraHyperOS`, and the Plasma style recolour. Since `8f9317c` the map
  covers all 120 `.svgz` files of the pinned Fluent-kde tree: every file
  changes, no mapped Breeze literal remains and the accent blue is in 85 files;
  the build asserts all three. The map works on colour literals, so the Kvantum
  SVG shapes are still Fluent's. The package depends on `kvantum`, which is in
  both image package lists.
- `halcora-branding` — `os-release`, Calamares branding with a placeholder mark,
  two authored vector wallpapers (also a Plasma wallpaper package) and the
  store's featured listing at `/usr/share/discover/featuredurlrc`. Installed in
  the image and verified in the 2026-12-30 live boots and the `831c504`
  installed systems (os-release, Halcora wallpaper selected by the layout); the
  store listing has not yet been loaded in Discover and the wallpaper picker
  metadata was not separately audited.
- `halcora-defaults` — `/etc/skel/.config/kdeglobals` (HyperOS light palette and
  double-click) and `/etc/skel/.config/plasma-welcomerc` (pre-seeded so KDE
  Welcome Center does not auto-open over Halcora's first-run dialog).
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
  `plasma-apply-lookandfeel` call, an explicit `plasma-apply-wallpaperimage` to
  Halcora's light wallpaper when installed, and one KWin reconfigure.
- `scripts/fetch-themes.sh` — resolves upstream commits so packages pin rather
  than track. Build-time only, never shipped.
- `scripts/rewrite-lookandfeel-defaults` — rewrites only the `name=` key under
  `[plasmarc][Theme]` in a Global Theme's `contents/defaults`, and fails if the
  group or key is missing or duplicated. Used by both layout PKGBUILDs.
- `scripts/rewrite-layout-wallpaper` — replaces Fluent's hard-coded
  `/home/vince/...` wallpaper path in its layout JS with Halcora's installed
  wallpaper and drops the invalid slide path. Used by `halcora-lookandfeel-win`.
- `iso/overlay/usr/local/bin/halcora-install` and `halcora-installer` — the
  installer and the Konsole/pkexec launcher around it (ADR-17). Partitions,
  unpacks the squashfs, copies the kernel to `/boot/vmlinuz-linux`, copies the
  live account's `~/.config` (layout, wallpaper, Kvantum, first-run marker),
  creates the user, builds the initramfs, installs GRUB (BIOS or UEFI
  `--removable`), removes live leftovers, generates a fresh machine ID, masks
  the networkd units, waits for the new partitions after `sfdisk` (`831c504`)
  and checks that `grub.cfg` has a Linux entry. Proven on `831c504`: full ISO on
  BIOS and UEFI/OVMF, lite ISO on UEFI/OVMF.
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
  for quick rootfs iteration). The 2026-12-30 boots use os-kit
  (https://github.com/Ron-warrior/os-kit), `bin/qemu-boot.py`, with no NIC and
  no sound device. The fix round (build `a44e8ef`) booted the full and lite
  images live (BIOS and UEFI/OVMF), applied both layouts and installed the full
  ISO on UEFI/OVMF; the installs on `831c504` were rebooted alone. The recipe
  and screenshots are in `docs/boot-proof/README.md`; network, sound, Secure
  Boot and real hardware are still untested.
- **GPU-accelerated paths cannot be tested in the VM.** The i7-10700F has no
  integrated GPU, so passing the RTX 2060 through leaves the host with no
  display. Graphics is native-only.
