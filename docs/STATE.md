# State

**The single file that answers "where are we?".** Verified facts only, with the
date and commit they were verified at. Update this at the end of every session.

If you are an agent reading this and the numbers look stale, re-verify them with
the commands in `docs/HANDOFF.md` before trusting them.

    Last verified: 2026-12-30
    Commit:        e13c4f4 -> 3657967 plus the 2026-12-30 boot-proof/theme commit
    Last green ISO: run 52658388505, 2026-12-30, push on 3657967 (published 2026.12.30)
    Last green Check: run 52658388546, 2026-12-30, 3657967; new commit pending
    Last green Windows app: run 52658388541, 2026-12-30, 3657967
    Verified by:   GitHub Actions API, releases API, QEMU boot, repository files
    First boot:    2026-12-30, QEMU/KVM, full 2026.12.30 ISO -> live Plasma + first-run + Windows layout
    Booted by anyone: YES — QEMU/KVM only (pre-fix full image from 3657967)
    Install completed by anyone: NO

---

## What actually exists

- **Repository**: https://github.com/Ron-warrior/halcora — public, GPL-3.0-or-later,
  default branch `main`. Project site: https://ron-warrior.github.io/halcora/
  (GitHub Pages' built-in builder serves `index.html` from `main`; the live page
  matched `index.html` byte for byte on 2026-12-30).
- **First real boot (2026-12-30).** Full report, five raw QEMU screendump PNGs
  and reproduction commands are in `docs/boot-proof/`. QEMU 8.2.2 with KVM
  (`-machine q35 -accel kvm -cpu host -m 2560 -smp 2 -vga std -display none
  -nic none`), BIOS/syslinux default entry, no disk, ~85 seconds to the live
  desktop. Verified: live Plasma 6 Wayland session, SDDM autologin to `live`,
  Halcora first-run dialog **"Welcome to Halcora — Start with the Windows-style
  layout?"**, MiSans Yes/No dialog, and the Windows layout applied (blue
  four-square Start button, light taskbar, Fluent launcher titled **Halcora
  Live**). Not tested: installer, installed reboot, UEFI/OVMF, lite image, macOS
  layout, network, sound, real hardware. The booted image was built from
  `3657967` before branding and Kvantum were added, so its background was plain
  white and its Plasma style recolour was the old map. **The rebuilt image from
  this commit has not been booted yet.**
- **Eleven packages** in `packages/`. All are built by the `ISO` workflow in CI,
  and all eleven are now appended to the image list in `iso/build.sh`, including
  `halcora-branding`:
  - `halcora-lookandfeel-win` wraps Fluent-kde at `44794f2`;
    `halcora-lookandfeel-macos` wraps WhiteSur-kde at `cf4df59`. Each renames its
    Global Theme to `org.halcora.lookandfeel.win` / `.macos`, strips the palette
    and cursor lines from `contents/defaults`, points the desktop theme at
    `HalcoraHyperOS` through the section-scoped
    `scripts/rewrite-lookandfeel-defaults` helper (only `name=` under
    `[plasmarc][Theme]`; decoy/failure cases are tested in `Check`), changes
    upstream `widgetStyle=kvantum-dark` to light `widgetStyle=kvantum`, and
    depends on its icon theme and `halcora-theme-hyperos`. The Windows layout
    applied in the first QEMU boot (pre-helper version); the macOS layout and the
    new helper/Kvantum changes have not been booted.
  - `halcora-icons-fluent`, `halcora-icons-whitesur` (passes `-p` so the Apple
    logo never ships) and `halcora-cursors-whitesur` (the only package that
    compiles anything: `rsvg-convert` + `xcursorgen`). Cursors have not been
    looked at on a desktop.
  - `halcora-theme-hyperos` depends on `kvantum` and ships two hand-authored
    colour schemes, an Aurorae decoration recoloured from Fluent literals,
    recoloured light and dark Kvantum configs and SVGs (`HalcoraHyperOS` and
    `HalcoraHyperOSDark`), a global `/etc/xdg/Kvantum/kvantum.kvconfig` selecting
    `[General] theme=HalcoraHyperOS`, and a partial Plasma style recolour. The
    recolour map was verified against the pinned Fluent-kde tree, not a CI build
    log (the job-log API returned 403): 120 `.svgz` files, 79 match the map, 69
    have their Breeze accent `#3daee9` changed to `#3482FF`; the old map touched
    only 14 files and left the accent in 69. The build fails if the accent
    matches zero files; it skips the style with a note only if no mapped literal
    matches at all. Still partial: 41 files untouched, Breeze base colours
    remain, and Kvantum's `.svg` shapes are still Fluent's. Not visually
    confirmed.
  - `halcora-defaults` writes `/etc/skel/.config/kdeglobals` (HyperOS light
    scheme, double-click).
  - `halcora-layout` installs `scripts/halcora-layout` to `/usr/bin` and depends
    on both layouts, `plasma-workspace` and `qt6-tools`.
  - `halcora-first-run` asks one question at first login (Windows or macOS
    layout), then offers Xiaomi's MiSans page; writes its marker first. It
    showed its dialog and applied the Windows layout in the first QEMU boot.
  - `halcora-migrate` copies a Windows profile's six user folders, read-only,
    refusing a dirty volume (ADR-10). Never run; command line only.
  - `halcora-branding` is **in the image** now: `/etc/os-release` override,
    Calamares branding with a placeholder mark, two authored SVG wallpapers
    (loose SVGs plus a Plasma wallpaper package) and the store's featured
    listing (`/usr/share/halcora/featured.json` and
    `/usr/share/discover/featuredurlrc`, the path Discover actually reads).
    archiso appends `IMAGE_ID` and `IMAGE_VERSION` to `/etc/os-release` at build
    time; not yet checked in a boot with branding. Wallpaper auto-selection and
    package metadata are unverified; the store listing has not been loaded in
    Discover.
- **The image** (`iso/build.sh`, `iso/profile/`, `iso/overlay/`):
  - Built by `iso.yml` from a delta over archiso's `releng` profile, with all
    eleven Halcora packages built from the same commit and passed in through
    `HALCORA_REPO`.
  - `packages-full.x86_64` and `packages-lite.x86_64` select the tier; both now
    include `kvantum` (Arch extra 1.1.9-1). Full: `plasma-meta`, KDE apps
    (Dolphin, Kate, Ark, Gwenview, Okular, KCalc, Konsole), Firefox,
    Flatpak/Discover, CUPS, BlueZ, Noto emoji, JACK. Lite:
    `plasma-desktop`/`plasma-workspace`/`kwin` plus Dolphin, Kate, Ark, Konsole
    and the desktop basics; no Discover, Flatpak, Firefox, CUPS, BlueZ, extra
    KDE apps.
  - SDDM autologin to a `live` account (`sysusers.d`), `Session=plasma`
    (Wayland), NetworkManager. The live `/home/live` carries the HyperOS
    `kdeglobals` and the first-run autostart entry.
  - `halcora-install` (bash, executable) replaces Calamares (ADR-17): asks for a
    disk and typed confirmation, partitions UEFI (ESP + root) or BIOS (single
    partition), unpacks the squashfs, creates the user, installs GRUB, removes
    live-session leftovers. Launched through `halcora-installer` in a Konsole
    window under pkexec, allowed by the polkit rule. **Never started.**
  - Two UEFI boot entries: default on nouveau, and a copy with
    `module_blacklist=nouveau,nouveau_drm nouveau.modeset=0` (ADR-8).
  - `Check` workflow (`check.yml`) validates package names against the Arch
    repos, duplicates, lite shorter than full, shell/PKGBUILD syntax, layout ids,
    colour schemes, palette rule, JSON/SVG, featured listing, package/image list
    agreement (all eleven packages in `iso/build.sh`), the section-scoped `name=`
    rewrite with fixtures, Kvantum selection consistency, decoration name,
    `install_dir` vs the installer, and that Calamares has not crept back into
    `iso/`. Green at `3657967`; the new steps run on the next push.
- **Downloadable ISO**, published as a moving `prealpha` pre-release:
  - Assets now: `halcora-full-2026.12.30-x86_64.iso` — 1,990,328,320 bytes
    (1.85 GiB), SHA-256
    `14cbc9a140c9471c3e042a20d93279b37d463a202abaccf366b8cae2cdc3227f`;
    `halcora-lite-2026.12.30-x86_64.iso` — 1,547,599,872 bytes (1.44 GiB),
    SHA-256
    `070bfc646912828fa122dc44a5892d1501e6ae716d4790ed358aa9cc75faa366`;
    `Halcora.exe` (65,877,761 bytes, built from `3657967`); and `SHA256SUMS`.
    Built from `3657967`. The full one is the booted image.
  - The stale November ISOs were deleted by the release job on 2026-12-30.
  - This commit changes `iso/`/`packages/`/`scripts/`/workflows, so the `ISO`
    workflow rebuilds and replaces these assets (same date unless UTC passes
    midnight). The rebuilt image adds branding, Kvantum and the theme fixes; its
    size against the 2 GiB cap is not yet known.
- **Windows launcher** (`windows/Halcora.Launcher/`, C# WinForms, .NET 8,
  self-contained single file):
  - CI builds `Halcora.exe`, runs `--self-test`, and attaches it to `prealpha`
    with `gh release upload --clobber`. Last green 2026-12-30 (`3657967`).
  - Sizing computed at launch: `vm = available - max(1 GB, total/16)`, capped at
    75% of total, floored at 512 MB (tight below 2 GB), rounded to 256 MB;
    `vmCpus = clamp(logical - 2, 1, 8)`, one fewer at >=50% CPU load. Tier:
    full at >=8 GB and >=4 cores, else lite.
  - Sparse qcow2 disk with a 64 GB ceiling, `discard=unmap`. QEMU installed via
    `winget` (`SoftwareFreedomConservancy.QEMU`) if missing; falls back to
    https://qemu.weilnetz.de/w64/.
  - **Never double-clicked on Windows.** Self-test is the only execution.
  - `windows/Halcora-VM.ps1` is the PowerShell fallback; `Halcora.cmd` was
    deleted earlier.
- **Project site** `index.html`: browser preview (v86, 32-bit Buildroot Linux
  from jsDelivr) plus the sizing-rule mirror with five self-check cases. The v86
  boot and 5/5 checks were verified by the web inspector on 2026-11-19; the tier
  wording was corrected on 2026-12-30 (removed disk figures and a "you can
  disagree" claim the Windows app does not implement). Not Halcora in a browser.
- **Existing Plasma install**: `packages/install-existing-plasma.sh` builds and
  installs the seven desktop-facing packages on an existing Arch + KDE Plasma 6
  system. The theme package pulls in `kvantum` as a dependency. CI builds those
  packages, but **the script itself has never run**.

## What actually happened, and what has never happened

Happened on 2026-12-30 in QEMU/KVM (full 2026.12.30 image, pre-fix):
SDDM autologin, the `live` account, Plasma 6 Wayland, the first-run dialog, the
MiSans offer, and the Windows layout applied to taskbar and launcher.

Everything below is still genuinely untested:

- **Starting or completing an install** with `halcora-install`; the installer
  has never been launched.
- **Booting the rebuilt image** with branding, Kvantum and the new theme
  rewrites; seeing Halcora wallpapers, Kvantum widgets or the Plasma style
  recolour on screen.
- **The macOS layout** on a desktop.
- **UEFI/OVMF boot**, the **lite image**, **network**, **sound**, and real
  hardware.
- **The installed system rebooting.**
- **The store listing in Discover**; `halcora-branding` has not been seen in a
  boot.
- `Halcora.exe` has **never been opened** by a person; `Halcora-VM.ps1` never run.
- `halcora-migrate` has **never run** against an NTFS volume.
- `packages/install-existing-plasma.sh` has never run.

## The next blockers

1. **KDE's Welcome Center covers Halcora's first-run dialog.** It opened in
   front of the dialog on the first boot. A new user must close it first. Not
   fixed yet; candidate fix is hiding its autostart in the image.
2. **Re-boot the rebuilt image**, then test the installer on a sacrificial disk
   or VM disk. `docs/TESTING.md` is the protocol; `docs/boot-proof/README.md`
   has the QEMU recipe.
3. **Visual theme check.** Try the rebuilt image (or
   `packages/install-existing-plasma.sh` on Arch + Plasma 6) and report whether
   the Kvantum theme, the HyperOS colours, the partial Plasma style and the
   macOS layout actually appear.

## Live hazards, with numbers

- **2 GiB release limit.** Booted full ISO: 1,990,328,320 bytes against
  2,147,483,648: **157,155,328 bytes (149.9 MiB) headroom**. Lite:
  1,547,599,872 bytes. The rebuilt image adds `kvantum` and `halcora-branding`;
  watch the CI size check. `iso.yml` measures each ISO and fails with a readable
  message rather than an opaque 422. Check the full image's size before adding
  packages.
- **`install_dir` coupling.** `iso/profile/profiledef.sh` sets
  `install_dir="halcora"`, and `iso/overlay/usr/local/bin/halcora-install`
  hard-codes `/run/archiso/bootmnt/halcora/x86_64/airootfs.sfs`. A CI check fails
  when they disagree.
- **Erase-disk only.** `halcora-install` wipes the disk the user names. A test
  machine holding another OS is at risk.
- **No NVIDIA path.** The live session uses nouveau. The RTX 2060 target machine
  will not have the proprietary driver (ADR-16).
- **Plasma style recolour is partial and unverified on screen.** It changes 79
  of 120 `.svgz` files and the accent in 69; 41 files and Breeze base colours
  remain. It was checked against the pinned tree, not a CI build log. If the
  accent matches zero files, the package build fails. If no mapped literal
  matches at all, the style is skipped with a log note and Plasma falls back to
  Breeze.
- **Kvantum / branding in the new image are untested.** The app is in both
  package lists, `halcora-theme-hyperos` depends on it, and the global config
  selects `HalcoraHyperOS`; no boot with them has happened yet.
- **Plain white wallpaper after selecting a layout** was seen on the booted
  pre-branding image. Branding wallpapers are now installed; automatic selection
  after `halcora-lookandfeel` is not verified.
- **Welcome Center covers the first-run dialog** on first login (open bug).
- **`/etc/os-release` + archiso.** With branding installed, archiso appends
  `IMAGE_ID` and `IMAGE_VERSION` to the Halcora `/etc/os-release`; systemd's
  tmpfiles `L /etc/os-release` does not replace an existing regular file. Not yet
  checked in a boot.
- **No trademark search** has been done on the name. `docs/LEGAL.md`.

## Failure history (kept short)

1. `./iso/build.sh` exited 126: the executable bit does not survive checkout.
   Fixed by invoking `bash ./iso/build.sh`.
2. The ISO build failed because `syslinux` was missing from the package list.
   Fixed in `33fee82`.
3. The `Check` workflow failed in twelve seconds on `error: target not found:
   archlinux-keyring` — `archlinux:latest` ships no pacman databases. Fixed by
   syncing first.
4. ISO runs 11–15 (2026-12-27) failed in the new "Build Halcora packages" step;
   `e13c4f4` created the Kvantum and desktop-theme parent directories the theme
   package copies into. Run 16 on `e13c4f4` succeeded for both tiers and
   published the release.
5. The Plasma style recolour's original map matched only 14 of 120 `.svgz` files
   and left Breeze's blue accent in 69. Fixed on 2026-12-30 by mapping the
   literals actually present in the pinned Fluent-kde tree and failing the build
   when the accent matches nothing.
6. First boot (2026-12-30) found KDE Welcome Center covering the first-run
   dialog and a plain white background (no branding in that image).

## The installer is ours now (ADR-17)

`iso/overlay/usr/local/bin/halcora-install` is a bash script over Arch base
tools (`sfdisk`, `mkfs.*`, `unsquashfs`, `arch-chroot`, `grub-install`,
`genfstab`). It removes the live leftovers itself: `live.conf`, `autologin.conf`,
the polkit rule, the logind drop-in, the installer desktop entry and scripts,
the live SDDM drop-in, `/home/live`, the `live:` account lines and
`/etc/machine-id`. Calamares is gone from `iso/`; the `Check` workflow fails if
it returns there. Its `/etc/calamares` branding files survive only inside
`halcora-branding`, which is now in the image.

**Nothing in the installer has run.** It partitions disks, and its first real
execution is also its first test. `docs/TESTING.md` covers how to report it.
