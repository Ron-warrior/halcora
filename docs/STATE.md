# State

**The single file that answers "where are we?".** Verified facts only, with the
date and commit they were verified at. Update this at the end of every session.

If you are an agent reading this and the numbers look stale, re-verify them with
the commands in `docs/HANDOFF.md` before trusting them.

    Last verified: 2026-12-30
    Commit:        86c91e3 (booted full + lite); later docs/boot-proof commits change docs only
    Last green ISO: run 52679615884, 2026-12-30, push on 86c91e3 (published 2026.12.30)
    Last green Check: run 52679615882, 2026-12-30, 86c91e3
    Last green Windows app: run 52658388541, 2026-12-30, 3657967
    Verified by:   GitHub Actions API, releases API, QEMU/KVM boots, repository files
    First boot:    2026-12-30, QEMU/KVM, full 2026.12.30 ISO -> live Plasma + first-run + Windows layout
    Booted by anyone: YES — QEMU/KVM only (full and lite from 86c91e3; earlier full images from 3657967 and f3e282a)
    Install completed by anyone: NO

---

## What actually exists

- **Repository**: https://github.com/Ron-warrior/halcora — public, GPL-3.0-or-later,
  default branch `main`. Project site: https://ron-warrior.github.io/halcora/
  (GitHub Pages' built-in builder serves `index.html` from `main`; run
  52679614365 built and deployed successfully, and the live page returned HTTP
  200 and matched `index.html` byte for byte on 2026-12-30).
- **Boots (2026-12-30, QEMU 8.2.2/KVM, BIOS/syslinux, no disk, no NIC):**
  - **First boot (`3657967`, full):** live Plasma 6 Wayland desktop, first-run
    dialog, MiSans offer, Windows layout applied. The image predated branding
    and Kvantum, its background was plain white, and KDE's Welcome Center covered
    the dialog. Report and captures remain in `docs/boot-proof/` as history.
  - **Second boot (`f3e282a`, full):** branding and Kvantum config were present
    (`NAME="Halcora"`, `widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight`,
    `plasmarc name=HalcoraHyperOS`), but Welcome Center still covered the
    first-run dialog, the Fluent layout's `/home/vince/...` wallpaper path made
    Plasma fall back to the stock KDE flower wallpaper, and the ungenerated
    `en_US.UTF-8` locale produced Qt warnings. Notes:
    `docs/boot-proof/f3e282a-boot-notes.md`.
  - **Final boot (`86c91e3`, full and lite):** full reached the live desktop in
    about 100 s and lite in about 105 s with `-m 4096 -smp 2 -vga std -display
    none -nic none`. Proved from raw QEMU screendumps at 1280x800: the first live
    desktop shows Halcora's **"Welcome to Halcora"** first-run dialog directly
    with **no KDE Welcome Center** covering it (full and lite); after choosing
    Windows and No to MiSans, the desktop shows the **Halcora wallpaper**
    (pale blue/white `halcora-light.svg`, not the stock KDE flower) and the
    Windows taskbar / HyperOS-light shell (full and lite); `/etc/os-release`
    shows `NAME="Halcora"`, `PRETTY_NAME="Halcora (prealpha)"`, `ID=halcora`,
    `IMAGE_ID=halcora-full`, `IMAGE_VERSION=2026.12.30`; `kreadconfig6` shows
    `widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight`, and plasma theme
    `HalcoraHyperOS`; the desktop config has
    `Image=file:///usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`
    and `SlidePaths=/usr/share/plasma/wallpapers,/usr/share/wallpapers` with no
    `/home/vince` path; `/etc/locale.conf` is `LANG=C.UTF-8`, `locale` reports
    `C.UTF-8`, and the Qt locale warnings are gone; Dolphin opens as a
    Qt/Kvantum-styled window on the Halcora desktop. Full report:
    `docs/boot-proof/README.md`; notes: `docs/boot-proof/86c91e3-boot-notes.md`;
    screenshots: `docs/boot-proof/halcora-2026.12.30-final-*.png`. Not tested:
    installer, installed reboot, UEFI/OVMF, macOS layout, network, sound, real
    hardware, Discover listing.
- **Eleven packages** in `packages/`. All are built by the `ISO` workflow in CI,
  and all eleven are appended to the image list in `iso/build.sh`, including
  `halcora-branding`:
  - `halcora-lookandfeel-win` wraps Fluent-kde at `44794f2`;
    `halcora-lookandfeel-macos` wraps WhiteSur-kde at `cf4df59`. Each renames its
    Global Theme to `org.halcora.lookandfeel.win` / `.macos`, strips the palette
    and cursor lines from `contents/defaults`, points the desktop theme at
    `HalcoraHyperOS` through the section-scoped
    `scripts/rewrite-lookandfeel-defaults` helper (only `name=` under
    `[plasmarc][Theme]`; decoy/failure cases are tested in `Check`), changes
    upstream `widgetStyle=kvantum-dark` to light `widgetStyle=kvantum`, and
    depends on its icon theme and `halcora-theme-hyperos`. The Windows package
    calls `scripts/rewrite-layout-wallpaper` to replace upstream Fluent's
    `file:///home/vince/.local/share/wallpapers/Fluent/contents/images/1920x1080.jpg`
    with `file:///usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`
    and remove `/home/vince/.local/share/wallpapers,` from `SlidePaths`; it also
    asserts the result and lists `halcora-branding` as an optdepend. The Windows
    layout applied in the `86c91e3` full and lite boots with the Halcora
    wallpaper. The macOS layout has not been applied or tested on a desktop.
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
    matches at all. On the `86c91e3` Windows-layout boot, `widgetStyle=kvantum`
    and `ColorScheme=HalcoraHyperOSLight` were shown in the config screenshot and
    the styled desktop/taskbar/Dolphin were captured. Still partial: 41 files
    untouched, Breeze base colours remain, and Kvantum's `.svg` shapes are still
    Fluent's; not a pixel-level audit.
  - `halcora-defaults` writes `/etc/skel/.config/kdeglobals` (HyperOS light
    scheme, double-click) and `/etc/skel/.config/plasma-welcomerc`
    (`LastSeenVersion=6.8.4`, `ShowUpdatePage=false`, `LiveEnvironment=false`).
    The live account has the same `plasma-welcomerc` seeded in `iso/overlay`.
  - `halcora-layout` installs `scripts/halcora-layout` to `/usr/bin` and depends
    on both layouts, `plasma-workspace` and `qt6-tools`. After applying a layout
    it runs `plasma-apply-wallpaperimage` with
    `/usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`,
    then reconfigures KWin. This covers both layouts (WhiteSur's layout JS sets
    no wallpaper) and only runs when that file exists. Exercise of the Windows
    path in `86c91e3` succeeded; the macOS path is untested.
  - `halcora-first-run` asks one question at first login (Windows or macOS
    layout), then offers Xiaomi's MiSans page; writes its marker first. It showed
    its dialog and applied the Windows layout in the `3657967` and `86c91e3`
    QEMU boots (full and lite in `86c91e3`), with no Welcome Center covering it.
  - `halcora-migrate` copies a Windows profile's six user folders, read-only,
    refusing a dirty volume (ADR-10). Never run; command line only.
  - `halcora-branding` is in the image and verified in the `86c91e3` boot:
    `/etc/os-release` override (`NAME="Halcora"`, `ID=halcora`,
    `IMAGE_ID=halcora-full`, `IMAGE_VERSION=2026.12.30`), Calamares branding
    with a placeholder mark (inert), two authored SVG wallpapers (loose SVGs
    plus a Plasma wallpaper package at `/usr/share/wallpapers/Halcora`), and the
    store's featured listing (`/usr/share/halcora/featured.json` and
    `/usr/share/discover/featuredurlrc`, the path Discover actually reads). The
    desktop `Image=` path to `halcora-light.svg` is proven; the wallpaper
    package's picker metadata was not separately audited. The store listing has
    not been loaded in Discover.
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
    `kdeglobals`, the first-run autostart entry and the pre-seeded
    `plasma-welcomerc`; `/etc/locale.conf` is `LANG=C.UTF-8` (built into glibc,
    so no ungenerated locale warning).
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
    `install_dir` vs the installer, Welcome Center pre-seeding, the layout
    wallpaper rewrite and post-layout wallpaper call, and that Calamares has not
    crept back into `iso/`. Green at `86c91e3`, run 52679615882.
- **Downloadable ISO**, published as a moving `prealpha` pre-release, now built
  from `86c91e3`:
  - Assets: `halcora-full-2026.12.30-x86_64.iso` — 1,992,196,096 bytes
    (1.86 GiB), SHA-256
    `ff8a01147bf49089f93af196e33989fe62dac809aeed44fe49bc7728ef5d7161`;
    `halcora-lite-2026.12.30-x86_64.iso` — 1,549,041,664 bytes (1.44 GiB),
    SHA-256
    `c1ae2b244c9bba4bcd703f0a8fb56d8d837a60d23ec68d7c2d3dbe610d315cc0`;
    `Halcora.exe` (65,877,761 bytes, built from `3657967`, unchanged);
    `SHA256SUMS` (202 bytes, SHA-256
    `3f87aa03c5f049c74523d7f89d1d5b4674012b5ba4b03e54e643286240de87a0`).
    Both the full and lite ISOs were booted in QEMU/KVM. The release body was
    updated from `86c91e3` and no longer calls Welcome Center a known issue.
  - The stale November ISOs were deleted by the release job on 2026-12-30.
  - The final boot-proof documentation commit changes no `iso/`, `packages/` or
    `scripts/` files, so it does not rebuild the ISOs.
- **Windows launcher** (`windows/Halcora.Launcher/`, C# WinForms, .NET 8,
  self-contained single file):
  - CI builds `Halcora.exe`, runs `--self-test`, and attaches it to `prealpha`
    with `gh release upload --clobber`. Last green 2026-12-30 (`3657967`, run
    52658388541).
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
  system, excluding branding, defaults, first-run and migrate. The theme package
  pulls in `kvantum` as a dependency. The Windows layout now references the
  Halcora wallpaper installed by `halcora-branding`; without branding that file
  is absent, and `halcora-layout` only calls `plasma-apply-wallpaperimage` when
  the file exists (otherwise it leaves the current wallpaper). CI builds those
  packages, but **the script itself has never run**.

## What actually happened, and what has never happened

Happened on 2026-12-30 in QEMU/KVM:
SDDM autologin, the `live` account, Plasma 6 Wayland, the first-run dialog, the
MiSans offer, and the Windows layout applied to taskbar and launcher. On the
final `86c91e3` full and lite images: Halcora branding, Kvantum widgets, the
HyperOS light colour scheme and Plasma style, the Halcora wallpaper after
choosing Windows, Dolphin, `C.UTF-8` with no Qt locale warnings, and no KDE
Welcome Center covering the first-run dialog. Earlier `f3e282a` and `3657967`
boots are recorded in `docs/boot-proof/` as history.

Everything below is still genuinely untested:

- **Starting or completing an install** with `halcora-install`; the installer
  has never been launched.
- **The installed system rebooting.**
- **The macOS layout** on a desktop (its `halcora-layout` wallpaper call was not
  exercised; only the Windows layout was chosen in both final boots).
- **UEFI/OVMF boot**, **network**, **sound**, and real hardware (final boots used
  BIOS/syslinux with `-nic none` and no disk).
- **The store listing in Discover**; it has not been opened in Discover.
- **The Halcora wallpaper picker metadata** in System Settings (the desktop
  `Image=` path and wallpaper file were proven, not the picker entry).
- `Halcora.exe` has **never been opened** by a person; `Halcora-VM.ps1` never run.
- `halcora-migrate` has **never run** against an NTFS volume.
- `packages/install-existing-plasma.sh` has never run.
- KDE Welcome Center remains installed; it was not opened by hand in the final
  boots (it simply did not auto-open).

## The next blockers

1. **Test the installer on a sacrificial disk or VM disk**, then boot the
   installed system. `docs/TESTING.md` is the protocol;
   `docs/boot-proof/README.md` has the QEMU recipe.
2. **Test the macOS layout and UEFI/OVMF** on a booted image, plus real hardware,
   network, sound and the Discover listing.
3. **Finish the visual theme work.** The Windows-layout shell and Kvantum style
   are visible in the `86c91e3` screenshots, but the Plasma style recolour is
   still partial (41 untouched `.svgz` files, Breeze base colours, Fluent-shaped
   Kvantum SVGs) and `packages/install-existing-plasma.sh` has never run.

## Live hazards, with numbers

- **2 GiB release limit.** Booted full ISO: 1,992,196,096 bytes against
  2,147,483,648: **155,287,552 bytes (~148.1 MiB) headroom**. Lite:
  1,549,041,664 bytes. Check the full image's size before adding packages.
- **`install_dir` coupling.** `iso/profile/profiledef.sh` sets
  `install_dir="halcora"`, and `iso/overlay/usr/local/bin/halcora-install`
  hard-codes `/run/archiso/bootmnt/halcora/x86_64/airootfs.sfs`. A CI check fails
  when they disagree.
- **Erase-disk only.** `halcora-install` wipes the disk the user names. A test
  machine holding another OS is at risk.
- **No NVIDIA path.** The live session uses nouveau. The RTX 2060 target machine
  will not have the proprietary driver (ADR-16); `chwd` is not implemented.
- **Plasma style recolour is partial.** It changes 79 of 120 `.svgz` files and
  the accent in 69; 41 files and Breeze base colours remain, and Kvantum's SVG
  shapes are still Fluent's. Screenshots show the HyperOS-light Windows shell,
  not a pixel-level audit. If the accent matches zero files, the package build
  fails; if no mapped literal matches at all, the style is skipped with a log
  note and Plasma falls back to Breeze.
- **Existing Plasma installs have no Halcora wallpaper.** `halcora-lookandfeel-win`
  now points its layout JS at `/usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`
  (owned by `halcora-branding`, which `install-existing-plasma.sh` does not
  install); `halcora-layout` sets the wallpaper only if that file exists, so
  those installs keep their current wallpaper. The script has never run.
- **Welcome Center stays installed.** The fix is a pre-seeded
  `~/.config/plasma-welcomerc` (`LastSeenVersion=6.8.4`,
  `ShowUpdatePage=false`, `LiveEnvironment=false`) in the live account and
  `/etc/skel`; KDE's kded daemon otherwise launches `plasma-welcome` directly.
  Verified on `86c91e3` full and lite; opening Welcome Center by hand was not
  tested.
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
6. First boot (`3657967`, 2026-12-30) found KDE Welcome Center covering the
   first-run dialog and a plain white background (no branding in that image).
   The `Check` workflow then failed once on a `cmp` missing from the container;
   fixed by using `sha256sum` (commit `4957475`).
7. Second boot (`f3e282a`, 2026-12-30) found branding/Kvantum active but Welcome
   Center still covering the first-run dialog, the Fluent layout's
   `/home/vince/...` wallpaper path leaving the stock KDE flower on the desktop,
   and ungenerated `en_US.UTF-8` producing Qt locale warnings. Fixed in
   `86c91e3` with pre-seeded `plasma-welcomerc`,
   `scripts/rewrite-layout-wallpaper` plus the post-layout wallpaper call, and
   `LANG=C.UTF-8`. Verified by the third boot of both full and lite.

## The installer is ours now (ADR-17)

`iso/overlay/usr/local/bin/halcora-install` is a bash script over Arch base
tools (`sfdisk`, `mkfs.*`, `unsquashfs`, `arch-chroot`, `grub-install`,
`genfstab`). It removes the live leftovers itself: `live.conf`, `autologin.conf`,
the polkit rule, the logind drop-in, the installer desktop entry and scripts,
the live SDDM drop-in, `/home/live`, the `live:` account lines and
`/etc/machine-id`. Calamares is gone from `iso/`; the `Check` workflow fails if
it returns there. Its `/etc/calamares` branding files survive only inside
`halcora-branding`, which is in the image and has now been booted.

**Nothing in the installer has run.** It partitions disks, and its first real
execution is also its first test. `docs/TESTING.md` covers how to report it.
