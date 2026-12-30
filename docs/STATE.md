# State

**The single file that answers "where are we?".** Verified facts only, with the
date and commit they were verified at. Update this at the end of every session.

If you are an agent reading this and the numbers look stale, re-verify them with
the commands in `docs/HANDOFF.md` before trusting them.

    Last verified: 2026-12-30
    Commit:        e4c51f7 (full ISO installed and rebooted; full + lite live boots from 86c91e3)
    Last green ISO: run 52698488064, 2026-12-30, push on e4c51f7 (published 2026.12.30)
    Last green Check: run 52698487987, 2026-12-30, e4c51f7
    Last green Windows app: run 52658388541, 2026-12-30, 3657967
    Verified by:   GitHub Actions API, releases API, QEMU/KVM boots and install, repository files
    First boot:    2026-12-30, QEMU/KVM, full 2026.12.30 ISO -> live Plasma + first-run + Windows layout
    Booted by anyone: YES — QEMU/KVM only (full from e4c51f7 installed and rebooted; full + lite from 86c91e3; earlier full from 3657967 and f3e282a)
    Install completed by anyone: YES — QEMU/KVM only, BIOS/syslinux, full ISO from e4c51f7 (2026-12-30); one installed unit fails

---

## What actually exists

- **Repository**: https://github.com/Ron-warrior/halcora — public, GPL-3.0-or-later,
  default branch `main`. Project site: https://ron-warrior.github.io/halcora/
  (GitHub Pages' built-in builder serves `index.html` from `main`; run
  52698485899 built and deployed successfully on e4c51f7 on 2026-12-30. The
  docs commit that adds this report also updates `index.html`, so Pages runs
  again on it; the live page was checked after that push).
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
    screenshots: `docs/boot-proof/halcora-2026.12.30-final-*.png`. Not tested in
    those live boots: UEFI/OVMF, macOS layout, network, sound, real hardware,
    Discover listing.
  - **Install and installed boot (`e4c51f7`, full, QEMU/KVM, BIOS/syslinux, one
    blank 20 GiB virtio disk, no NIC):** the **first install run, on the
    `86c91e3` full ISO**, completed (`Halcora is installed on /dev/vda.`) but
    produced an unbootable disk: `/boot` on the target held only `grub/`, no
    kernel or initramfs, and `grub.cfg` had no Linux entry; booting the disk
    alone stopped at `grub>`. Commit `e4c51f7` fixed the installer (copy kernel
    to `/boot/vmlinuz-linux`, remove `archiso.conf`, run `mkinitcpio -P`, assert
    the Linux entry, copy live `~/.config`, plus the other fixes in the commit).
    The **second run, on the rebuilt full ISO from `e4c51f7`**, was started from
    **Install Halcora** on the live desktop as the normal live user: prompts and
    answers were `vda`, `vda`, `Halcora Tester`, `tester`, `halcora2026` twice;
    it printed `Initcpio image generation successful`, `Found linux image:
    /boot/vmlinuz-linux`, `Found initrd image: /boot/initramfs-linux.img` and
    `Halcora is installed on /dev/vda.` Booting the disk alone at 07:27:35 UTC
    reached GRUB (`Booting 'Halcora Linux'`) and SDDM (`Halcora Tester`, 07:28:26
    UTC); password entry reached the **installed Plasma 6 Wayland desktop** at
    07:28:51 UTC. The installed desktop kept the Windows layout, Halcora
    wallpaper, `widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight`, Plasma
    theme `HalcoraHyperOS`, the `Image=file:///usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`
    path and the `first-run-done` marker from the live session, with no
    first-run dialog. `/boot` has `vmlinuz-linux` (17,494,528 bytes) and
    `initramfs-linux.img` (15,732,476 bytes); root's shell is `/usr/bin/bash`;
    `tester` is in network, wheel, audio, storage and video; `sudo id -u` gives
    `0`; `getent passwd live` prints nothing and `/home` holds only `tester`;
    `/etc/sysusers.d` and `/etc/polkit-1/rules.d` are empty; there is no
    `/etc/systemd/system/sddm.service.d`; `/etc/sddm.conf.d/10-halcora.conf`
    sets only `NumLock=on` and `Theme Current=breeze`; `pacman-init.service` is
    not-found; `iwd.service` is disabled; `sddm.service` is enabled without
    autologin; locale is `C.UTF-8`. **Still broken:**
    `systemctl --failed` shows `systemd-networkd-wait-online.service loaded
    failed failed`; journal: `Dec 30 07:30:46 halcora
    systemd-networkd-wait-online[851]: Timeout occurred while waiting for
    network connectivity.` and `Dec 30 07:30:46 halcora systemd[1]: Failed to
    start Wait for Network to be Online.` Cause: `/etc/machine-id` is removed by
    the installer, so first boot logs `Applying preset policy.` at 07:27:51 UTC
    and re-creates the `multi-user.target.wants/systemd-networkd.service` and
    `network-online.target.wants/systemd-networkd-wait-online.service` symlinks;
    with no `.network` files and `-nic none` the wait times out. Not fixed; a
    fix needs a new ISO and another boot. Full report and notes:
    `docs/boot-proof/README.md`, `docs/boot-proof/e4c51f7-install-notes.md`;
    screenshots: `docs/boot-proof/halcora-2026.12.30-install-fail-*.png` (first
    run) and `docs/boot-proof/halcora-2026.12.30-install-01..22-*.png` (second
    run).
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
    wallpaper, and was applied on the installed full system from `e4c51f7`. The
    macOS layout has not been applied or tested on a desktop.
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
    path in `86c91e3` live and on the installed `e4c51f7` system succeeded; the
    macOS path is untested.
  - `halcora-first-run` asks one question at first login (Windows or macOS
    layout), then offers Xiaomi's MiSans page; writes its marker first. It showed
    its dialog and applied the Windows layout in the `3657967` and `86c91e3`
    QEMU boots (full and lite in `86c91e3`), with no Welcome Center covering it.
    On the installed `e4c51f7` system it did not appear again (marker and config
    copied from the live account).
  - `halcora-migrate` copies a Windows profile's six user folders, read-only,
    refusing a dirty volume (ADR-10). Never run; command line only.
  - `halcora-branding` is in the image and verified in the `86c91e3` boot:
    `/etc/os-release` override (`NAME="Halcora"`, `ID=halcora`,
    `IMAGE_ID=halcora-full`, `IMAGE_VERSION=2026.12.30`), Calamares branding
    with a placeholder mark (inert), two authored SVG wallpapers (loose SVGs
    plus a Plasma wallpaper package at `/usr/share/wallpapers/Halcora`), and the
    store's featured listing (`/usr/share/halcora/featured.json` and
    `/usr/share/discover/featuredurlrc`, the path Discover actually reads). The
    desktop `Image=` path to `halcora-light.svg` is proven in the `86c91e3` live
    boots and the `e4c51f7` installed system; the wallpaper package's picker
    metadata was not separately audited. The store listing has not been loaded
    in Discover.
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
    partition), unpacks the squashfs, copies the live account's `~/.config`,
    creates the user, copies the kernel to `/boot/vmlinuz-linux`, builds the
    initramfs, installs GRUB, removes live-session leftovers, and fails if
    `grub.cfg` has no Linux entry. Launched through `halcora-installer` in a
    Konsole window under pkexec, allowed by the polkit rule. **Proven once:** a
    full install and reboot in QEMU/BIOS on the `e4c51f7` full ISO; first run on
    `86c91e3` failed at boot and was fixed in `e4c51f7`. UEFI and real-hardware
    installs are untested.
  - Two UEFI boot entries: default on nouveau, and a copy with
    `module_blacklist=nouveau,nouveau_drm nouveau.modeset=0` (ADR-8).
  - `Check` workflow (`check.yml`) validates package names against the Arch
    repos, duplicates, lite shorter than full, shell/PKGBUILD syntax, layout ids,
    colour schemes, palette rule, JSON/SVG, featured listing, package/image list
    agreement (all eleven packages in `iso/build.sh`), the section-scoped `name=`
    rewrite with fixtures, Kvantum selection consistency, decoration name,
    `install_dir` vs the installer, Welcome Center pre-seeding, the layout
    wallpaper rewrite and post-layout wallpaper call, and that Calamares has not
    crept back into `iso/`. Green at `e4c51f7`, run 52698487987.
- **Downloadable ISO**, published as a moving `prealpha` pre-release, now built
  from `e4c51f7`:
  - Assets: `halcora-full-2026.12.30-x86_64.iso` — 1,992,196,096 bytes
    (1.86 GiB), SHA-256
    `4c288464a16ed4374776cd8af87a34bfc4f8fcbec917bfae5f993892f76be973`;
    `halcora-lite-2026.12.30-x86_64.iso` — 1,549,041,664 bytes (1.44 GiB),
    SHA-256
    `491463fa6a296904e4e39ab4e4079f97bad06e4334a0124a0f2b35417de04f77`;
    `Halcora.exe` (65,877,761 bytes, built from `3657967`, unchanged, SHA-256
    `2817443f9bca8fe96276b9fc07e71bbef87c589ca0c0dd244c36dc2129533623`);
    `SHA256SUMS` (202 bytes, SHA-256
    `e2157a34c56785c30c0def37ebdcdf8f8470fce86ab5a65bcf5b31be8d9f72db`).
    The `e4c51f7` full ISO was downloaded, verified against `SHA256SUMS`, booted
    live, installed to a blank disk and rebooted in QEMU/KVM on 2026-12-30. The
    `e4c51f7` lite ISO was built and published but **not booted** (the lite boot
    was from `86c91e3`). The release body was updated from `e4c51f7` in that
    ISO run.
  - The stale November ISOs were deleted by the release job on 2026-12-30.
  - The install-proof documentation commit changes no `iso/`, `packages/`,
    `scripts/`, `store/` or workflow files, so it does not rebuild the ISOs.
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
boots are recorded in `docs/boot-proof/` as history. On the full `e4c51f7`
image: a real install with `halcora-install` to a blank QEMU disk, a GRUB boot of
that disk with no ISO attached, SDDM without autologin, login as the created
user, and the installed Plasma desktop with the Windows layout, Halcora
wallpaper, Kvantum style and HyperOS-light colours kept; the live account,
live sysusers/polkit/SDDM-autologin files and first-run dialog are gone from
the installed system. One installed unit, `systemd-networkd-wait-online.service`,
fails on first boot (see above).

Everything below is still genuinely untested or open:

- **Fixing the failed `systemd-networkd-wait-online.service`** on the installed
  system, and a second install from an ISO that includes the fix.
- **UEFI/OVMF install and boot** (the proven install and both live boots used
  BIOS/syslinux), and **real hardware**.
- **Network and sound**: the QEMU runs used `-nic none` and no sound device.
- **The macOS layout** on a desktop (its `halcora-layout` wallpaper call was not
  exercised; only the Windows layout was chosen in the final boots and the
  installed system).
- **The lite ISO from `e4c51f7`**: built and published, not booted.
- **The `copytoram` squashfs path and live-device recovery** added to the
  installer in `e4c51f7`: not exercised by the `-cdrom` run.
- **The store listing in Discover**; it has not been opened in Discover.
- **The Halcora wallpaper picker metadata** in System Settings (the desktop
  `Image=` path and wallpaper file were proven, not the picker entry).
- `Halcora.exe` has **never been opened** by a person; `Halcora-VM.ps1` never run.
- `halcora-migrate` has **never run** against an NTFS volume.
- `packages/install-existing-plasma.sh` has never run.
- KDE Welcome Center remains installed; it was not opened by hand in the final
  boots or the installed system (it simply did not auto-open).

## The next blockers

1. **Fix the first-boot systemd preset failure** (`systemd-networkd-wait-online`
   failing because `/etc/machine-id` is removed): generate the machine ID in
   the target (`arch-chroot "$TARGET" systemd-machine-id-setup`) and/or mask the
   networkd units, rebuild the ISO, install again and confirm
   `systemctl --failed` is clean. `docs/HANDOFF.md` has the failure-to-action row.
2. **Test UEFI/OVMF, the macOS layout, network, sound and real hardware**, plus
   the Discover listing, the wallpaper picker, the `copytoram` path, the macOS
   layout and the lite ISO from `e4c51f7`.
3. **Finish the visual theme work.** The Windows-layout shell and Kvantum style
   are visible in the `86c91e3` live and `e4c51f7` installed screenshots, but
   the Plasma style recolour is still partial (41 untouched `.svgz` files,
   Breeze base colours, Fluent-shaped Kvantum SVGs) and
   `packages/install-existing-plasma.sh` has never run.

## Live hazards, with numbers

- **2 GiB release limit.** Booted and installed `e4c51f7` full ISO:
  1,992,196,096 bytes against 2,147,483,648: **155,287,552 bytes (~148.1 MiB)
  headroom**. Lite: 1,549,041,664 bytes. Check the full image's size before
  adding packages.
- **First-boot networkd preset.** Removing `/etc/machine-id` makes systemd
  apply its preset policy on first boot, which re-enables `systemd-networkd` and
  `systemd-networkd-wait-online.service`; with no `.network` files and no NIC
  the wait-online unit fails (`Timeout occurred while waiting for network
  connectivity.`). Generate the machine ID in the target and/or mask the
  networkd units in a future image.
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
8. The first install run (full `86c91e3` ISO, 2026-12-30) printed `Halcora is
   installed on /dev/vda.` but the disk stopped at `grub>`: archiso had left the
   kernel on the ISO, so the target `/boot` held only `grub/`, no initramfs was
   built for the target, and `grub.cfg` had no Linux entry. Fixed in `e4c51f7`
   (copy kernel, remove `archiso.conf`, `mkinitcpio -P`, assert the Linux entry,
   copy live `~/.config`). The rebuilt `e4c51f7` full ISO installed and rebooted.
   Its installed system leaves `systemd-networkd-wait-online.service` failed
   (`Timeout occurred while waiting for network connectivity.`); not fixed yet.

## The installer is ours now (ADR-17)

`iso/overlay/usr/local/bin/halcora-install` is a bash script over Arch base
tools (`sfdisk`, `mkfs.*`, `unsquashfs`, `arch-chroot`, `grub-install`,
`genfstab`). It removes the live leftovers itself: `live.conf`, `autologin.conf`,
the polkit rule, the logind drop-in, the installer desktop entry and scripts,
the live SDDM drop-in, `/home/live`, the `live:` account lines and
`/etc/machine-id`. Calamares is gone from `iso/`; the `Check` workflow fails if
it returns there. Its `/etc/calamares` branding files survive only inside
`halcora-branding`, which is in the image and has now been booted and installed.

**Proven once, not finished.** The `e4c51f7` full ISO installed to a blank 20 GiB
QEMU disk (BIOS/syslinux) and rebooted to the installed desktop; the first run
on `86c91e3` produced an unbootable disk and is why `e4c51f7` exists. UEFI,
real hardware, a second install on the fixed image, and the first-boot
`systemd-networkd-wait-online.service` failure are still open.
`docs/TESTING.md` covers how to report an install.
