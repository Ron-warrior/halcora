# State

**The single file that answers "where are we?".** Verified facts only, with the
date and commit they were verified at. Update this at the end of every session.

If you are an agent reading this and the numbers look stale, re-verify them with
the commands in `docs/HANDOFF.md` before trusting them.

    Last verified: 2026-12-30
    Commit:        831c504 (full ISO installed and rebooted on BIOS and UEFI/OVMF; lite ISO installed and rebooted on UEFI/OVMF)
    Last green ISO: run 52719010366, 2026-12-30, push on 831c504 (published 2026.12.30)
    Last green Check: run 52719010423, 2026-12-30, 831c504
    Last green Windows app: run 52658388541, 2026-12-30, 3657967
    Verified by:   GitHub Actions API, releases API, QEMU/KVM BIOS and UEFI boots and installs, repository files
    First boot:    2026-12-30, QEMU/KVM, full 2026.12.30 ISO -> live Plasma + first-run + Windows layout
    Booted by anyone: YES — QEMU/KVM only (full from 831c504 on BIOS and UEFI; lite from 831c504 on UEFI; live full + lite from 86c91e3; earlier full from 3657967, f3e282a and e4c51f7)
    Install completed by anyone: YES — QEMU/KVM only, BIOS and UEFI/OVMF (full + lite); systemctl --failed prints 0 loaded units listed.

---

## What actually exists

- **Repository**: https://github.com/Ron-warrior/halcora — public, GPL-3.0-or-later,
  default branch `main`. Project site: https://ron-warrior.github.io/halcora/
  (GitHub Pages' built-in builder serves `index.html` from `main`). The docs-only
  commit that adds the 831c504 proof does not touch `index.html`, so the live
  page stays the same; Pages may still run a build because docs changed.
- **Clean install proof on `831c504` (2026-12-30, QEMU 8.2.2/KVM, no NIC, no
  sound, blank 20 GiB qcow2 disk, UEFI uses OVMF 4 MB with fresh vars per boot):**
  - **Full ISO on BIOS/syslinux:** installed from the live desktop with answers
    `vda`, `vda`, `Halcora Tester`, `tester`, `halcora2026` twice; printed
    `Halcora is installed on /dev/vda.` Booted alone through GRUB (`Booting
    'Halcora Linux'`) and SDDM (Halcora Tester) to the installed Plasma 6
    Wayland desktop. `systemctl --failed` printed `0 loaded units listed.`
    (`failed count: 0`, `preset lines: 0`, machine-id
    `b8cde68ad2694687ae832ccbf3a951d7`, all three `systemd-networkd*` units
    `masked`). `journalctl -b -p err` had only the KVM line `virt/tdx: TDX not
    supported by the host platform`.
  - **Full ISO on UEFI/OVMF:** GPT `/dev/vda1` 512M EFI System + `/dev/vda2`
    19.5G root, `mkfs.fat` OK, `Installing for x86_64-efi platform. Installation
    finished. No error reported.`, `Halcora is installed on /dev/vda.` Booted
    alone with fresh OVMF vars and no ISO through GRUB `Halcora Linux` and SDDM
    to the installed desktop. `systemctl --failed` printed `0 loaded units
    listed.` (`failed count: 0`, `preset lines: 0`, machine-id
    `e263333ecd5e470b9a29ce754cbf652c`, three `masked`). `/sys/firmware/efi`
    present; `lsblk`/`fstab` show vfat ESP at `/boot/efi` and ext4 root;
    `/boot/efi/EFI/BOOT/BOOTX64.EFI` exists (1,679,936 bytes in the listing).
    `efibootmgr` shows `UiApp`, `UEFI Misc Device` (BootCurrent 0001) and `EFI
    Internal Shell`, **no named "Halcora" NVRAM entry**: `grub-install
    --removable` uses the fallback path.
  - **Lite ISO on UEFI/OVMF:** installed the same way (`IMAGE_ID=halcora-lite`),
    booted alone with fresh OVMF vars through GRUB and SDDM to the installed
    lite desktop. `systemctl --failed` printed `0 loaded units listed.` (`failed
    count: 0`, `preset lines: 0`, machine-id
    `7210af6f25de43a0b28b3ac29ff667f4`, three `masked`).
  - **Kept from the live session on all three:** Windows layout, Halcora
    wallpaper (`Image=file:///usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`),
    `widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight`, Plasma theme
    `HalcoraHyperOS`, `first-run-done` marker; no first-run dialog on the
    installed desktop.
  - **Leftovers removed on all three:** `live: none`; `/home` only `tester`;
    `/etc/sysusers.d` and `/etc/polkit-1/rules.d` empty; no
    `/etc/systemd/system/sddm.service.d`; `/etc/sddm.conf.d/10-halcora.conf`
    only `NumLock=on` and `Theme Current=breeze`; root shell `/usr/bin/bash`;
    groups `tester network video storage audio wheel`; `bootctl status` says
    `systemd-boot not installed in ESP.` and `Secure Boot: disabled
    (unsupported)` on UEFI; no autologin.
  - Full report, screenshots and notes: `docs/boot-proof/README.md`,
    `docs/boot-proof/831c504-install-notes.md`, and
    `docs/boot-proof/halcora-2026.12.30-proof-{bios,uefi,lite}-*.png`. The failed
    first UEFI attempt on the `7ee0d10` build is
    `docs/boot-proof/halcora-2026.12.30-proof-uefi-fail-mkfs.png` (`mkfs.fat:
    unable to open : No such file or directory` after sfdisk had created the
    partitions: udev/lsblk race, fixed in `831c504` by `udevadm settle` and a
    retry loop).
- **Earlier QEMU/KVM boots (2026-12-30, history in `docs/boot-proof/`):**
  - `3657967` full live boot: first-run dialog, MiSans offer, Windows layout;
    no branding or Kvantum yet, stock white background, Welcome Center covered
    the dialog.
  - `f3e282a` full live boot: branding and Kvantum present, but Welcome Center
    still covered the dialog, stock KDE flower wallpaper, ungenerated locale
    produced Qt warnings.
  - `86c91e3` full and lite live boots: first-run dialog directly (no Welcome
    Center), Halcora wallpaper after Windows, `widgetStyle=kvantum`,
    `ColorScheme=HalcoraHyperOSLight`, `plasmarc` theme `HalcoraHyperOS`,
    desktop `Image=` path without `/home/vince`, `LANG=C.UTF-8` with no Qt
    locale warnings.
  - `e4c51f7` full install on BIOS: first install run on `86c91e3` printed
    `Halcora is installed on /dev/vda.` but the disk stopped at `grub>` (no
    kernel/initramfs in target `/boot`); `e4c51f7` fixed the installer and its
    full ISO installed and rebooted on BIOS, but the installed system left
    `systemd-networkd-wait-online.service` failed (removing `/etc/machine-id`
    made systemd re-apply preset policy and re-enable networkd; no NIC made the
    wait time out). `7ee0d10` added `systemd-machine-id-setup` and masked the
    networkd units; `831c504` added the partition wait and proved all three
    installs clean.
- **Eleven packages** in `packages/`. All are built by the `ISO` workflow in CI,
  and all eleven are appended to the image list in `iso/build.sh`, including
  `halcora-branding`. Both layout packages wrap pinned upstream Global Themes
  (`halcora-lookandfeel-win` → Fluent-kde `44794f2`;
  `halcora-lookandfeel-macos` → WhiteSur-kde `cf4df59`) and use the
  section-scoped `scripts/rewrite-lookandfeel-defaults`; the Windows package
  uses `scripts/rewrite-layout-wallpaper` and `halcora-layout` applies the
  Halcora wallpaper after either layout. The Windows layout was applied in live
  and installed boots on both firmware types; **the macOS layout has not been
  applied or tested on a desktop**.
  - `halcora-theme-hyperos` depends on `kvantum`, ships the two colour schemes,
    Aurorae decoration, Kvantum light/dark configs and SVGs, the global
    `/etc/xdg/Kvantum/kvantum.kvconfig` selecting `HalcoraHyperOS`, and a
    **partial** Plasma style recolour (79 of 120 `.svgz` files matched, accent
    changed in 69, 41 untouched, Breeze base colours remain; Kvantum SVG shapes
    are still Fluent's). Not a pixel-level audit.
  - `halcora-defaults`, `halcora-layout`, `halcora-first-run`,
    `halcora-migrate` (never run), `halcora-branding` (verified in live and
    installed boots: `NAME="Halcora"`, `ID=halcora`, `IMAGE_ID=halcora-full` or
    `halcora-lite`, `IMAGE_VERSION=2026.12.30`, Halcora wallpaper path; the
    Discover featured listing has not been loaded and wallpaper picker metadata
    was not audited), `halcora-icons-fluent`, `halcora-icons-whitesur`
    (Apple logo excluded), `halcora-cursors-whitesur`.
- **The image** (`iso/build.sh`, `iso/profile/`, `iso/overlay/`):
  - Built by `iso.yml` from a delta over archiso's `releng` profile, with all
    eleven Halcora packages built from the same commit and passed via
    `HALCORA_REPO`.
  - `packages-full.x86_64` includes `plasma-meta`, KDE apps (Dolphin, Kate, Ark,
    Gwenview, Okular, KCalc, Konsole), Firefox, Flatpak/Discover, CUPS, BlueZ,
    Noto emoji, JACK, `kvantum`. `packages-lite.x86_64` has
    `plasma-desktop`/`plasma-workspace`/`kwin` plus Dolphin, Kate, Ark, Konsole
    and the desktop basics; no Discover, Flatpak, Firefox, CUPS, BlueZ, extra
    KDE apps; `kvantum` is included in both tiers.
  - SDDM autologin to `live` (`Session=plasma`, Wayland), NetworkManager;
    `/etc/locale.conf` is `LANG=C.UTF-8`; live `~/.config` carries HyperOS
    `kdeglobals`, first-run autostart and pre-seeded `plasma-welcomerc`.
  - `halcora-install` (bash, executable; ADR-17) asks for a disk and typed
    confirmation, partitions UEFI (ESP + root) or BIOS (single partition), waits
    for the new partition devices after `sfdisk` (`udevadm settle` + retry
    `lsblk -lnpo PATH,PARTN`), unpacks the squashfs, copies the live account's
    `~/.config`, creates the user, copies the kernel to `/boot/vmlinuz-linux`,
    builds the initramfs, installs GRUB (BIOS or UEFI `--removable`), removes
    live-session leftovers, sets a fresh `/etc/machine-id` in the target
    (`systemd-machine-id-setup` after removing old target machine-id and
    `/var/lib/dbus/machine-id`), masks `systemd-networkd.service`,
    `systemd-networkd.socket` and `systemd-networkd-wait-online.service` in the
    target, and fails if `grub.cfg` has no Linux entry. Proven on `831c504`:
    full ISO on BIOS, full ISO on UEFI, lite ISO on UEFI (three clean installs,
    three clean reboots).
  - Two live UEFI boot entries: default (nouveau) and a copy with
    `module_blacklist=nouveau,nouveau_drm nouveau.modeset=0` (ADR-8).
  - `Check` workflow (`check.yml`) validates package names, duplicates, lite
    shorter than full, shell/PKGBUILD syntax, layout ids, colour schemes, palette
    rule, JSON/SVG, featured listing, package/image list agreement, the
    section-scoped `name=` rewrite, Kvantum selection, decoration name,
    `install_dir` vs installer, Welcome Center pre-seeding, layout wallpaper
    rewrite, and that Calamares is gone. Green at `831c504`, run `52719010423`.
- **Downloadable ISO**, published as a moving `prealpha` pre-release, built from
  `831c504` (release updated 2026-12-30T09:42:38Z; body starts `Built from
  831c5043daf4032bcdc27858aac21aba06d9b77e.`):
  - `halcora-full-2026.12.30-x86_64.iso` — **1,992,196,096 bytes** (1.86 GiB),
    SHA-256
    `d3193b726fb078ea53a94bbe1ba610a6ed86297d8714eaab4dc081dc1c6bc2b5`;
    verified against `SHA256SUMS` (`sha256sum -c` OK), installed and booted on
    BIOS and UEFI/OVMF on 2026-12-30.
  - `halcora-lite-2026.12.30-x86_64.iso` — **1,549,041,664 bytes** (1.44 GiB),
    SHA-256
    `7002a89f0f1fffb8c535ee1bcddb92ce4b53e7d014b57da8ae24a99763155448`;
    verified against `SHA256SUMS` (`sha256sum -c` OK), installed and booted on
    UEFI/OVMF on 2026-12-30.
  - `SHA256SUMS` — 202 bytes, SHA-256
    `8ef724dbee19aca6def9d0ace1a7e54bca1f88acbee8ec94a8a9a962998a6bb2`.
  - `Halcora.exe` — 65,877,761 bytes, built from `3657967`, unchanged, SHA-256
    `2817443f9bca8fe96276b9fc07e71bbef87c589ca0c0dd244c36dc2129533623`.
  - `iso.yml` release body says the full ISO was proved on BIOS only, and lists
    macOS layout, network, sound, real hardware and Secure Boot as untested; it
    was written at build time before the UEFI runs. It does not mention the lite
    UEFI proof. The boot-proof report is the current evidence.
  - Release body/asset history: `86c91e3` live-only; `e4c51f7` fixed install and
    was proved on BIOS only; `7ee0d10` added machine-id/networkd masks and
    proved on BIOS; `831c504` added the UEFI partition wait and proved on BIOS,
    UEFI and lite UEFI.
- **Windows launcher** (`windows/Halcora.Launcher/`, C# WinForms, .NET 8,
  self-contained single file): CI builds `Halcora.exe`, runs `--self-test`, and
  attaches it to `prealpha` with `gh release upload --clobber`. Last green
  2026-12-30 (`3657967`, run `52658388541`). **Never double-clicked on
  Windows.** `windows/Halcora-VM.ps1` is the PowerShell fallback; never run.
- **Project site** `index.html`: browser preview (v86, 32-bit Buildroot Linux
  from jsDelivr) plus the sizing-rule mirror with five self-check cases. Not
  Halcora in a browser. Not edited in the 831c504 docs commit.
- **Existing Plasma install**: `packages/install-existing-plasma.sh` builds and
  installs the seven desktop-facing packages on Arch + KDE Plasma 6, excluding
  branding, defaults, first-run and migrate. **The script itself has never run.**

## What actually happened, and what has never happened

Happened on 2026-12-30 in QEMU/KVM: live boots of full and lite (first-run
dialog without Welcome Center, Windows layout with Halcora wallpaper, Kvantum,
HyperOS-light colours, `C.UTF-8`, Dolphin); installs and solo boots of the full
`831c504` ISO on BIOS and on UEFI/OVMF and of the lite `831c504` ISO on
UEFI/OVMF; `systemctl --failed` prints `0 loaded units listed.` on all three;
fresh 32-hex machine-id and masked networkd units; live leftovers gone; SDDM
login, `sudo`, groups, root shell, `/boot` files and ESP verified; first-run
marker and layout/theme/wallpaper kept on the installed desktop.

Everything below is still genuinely untested or open:

- **Named UEFI NVRAM boot entry:** `grub-install --removable` adds no "Halcora"
  entry; OVMF booted the fallback `/boot/efi/EFI/BOOT/BOOTX64.EFI`. Firmware
  that requires a named NVRAM entry was not tested.
- **Real hardware and Secure Boot:** untested; images are unsigned, all runs
  used Secure Boot off. NVIDIA/`chwd` is not implemented.
- **Network with a real link and sound:** untested (`-nic none`, no sound
  device). NetworkManager is enabled; networkd is masked.
- **The macOS layout** on a desktop.
- **Lite ISO on BIOS/syslinux:** not tested (lite was tested on UEFI only).
- **The `copytoram` squashfs path and live-device recovery** added in `e4c51f7`:
  not exercised by `-cdrom` runs.
- **The store listing in Discover**; **the Halcora wallpaper picker metadata** in
  System Settings; opening KDE Welcome Center by hand (it stays installed and
  simply did not auto-open).
- **`Halcora.exe`** never opened by a person; `Halcora-VM.ps1` never run;
  **`halcora-migrate`** never run on NTFS; **`install-existing-plasma.sh`** never
  run.
- **Install-alongside:** not supported; disk is erased.
- **Cosmetic:** installed taskbar at 1280x800 shows no clock/date text;
  Plasma/Kvantum theme is still partial (41 untouched `.svgz`, Breeze base
  colours, Fluent-shaped Kvantum SVGs).

## The next blockers

1. **UEFI boot-entry hardening:** add a named NVRAM entry when efivars are
   writable (second `grub-install` without `--removable`, or `efibootmgr
   --create`), keeping the removable fallback; test on firmware that only boots
   named entries, with Secure Boot off and then on in a signed-image plan.
2. **Real hardware test** (10700F / RTX 2060 target), including network with a
   real link, sound, a real Windows disk for the installer path, Secure Boot
   off; then `chwd`/NVIDIA work (ADR-16).
3. **Untested paths:** macOS layout, lite ISO on BIOS, `copytoram`, Discover
   listing, wallpaper picker, `Halcora.exe`, `halcora-migrate`,
   `install-existing-plasma.sh`, install-alongside research.
4. **Finish the visual theme work:** partial Plasma style recolour (41 untouched
   `.svgz`, Breeze base colours, Fluent-shaped Kvantum SVGs).

## Live hazards, with numbers

- **2 GiB release limit.** Full ISO from `831c504`: 1,992,196,096 bytes against
  2,147,483,648: **155,287,552 bytes (~148.1 MiB) headroom**. Lite:
  1,549,041,664 bytes. Check the full image's size before adding packages.
- **First-boot networkd preset (fixed in `7ee0d10`, proven in `831c504`).**
  Removing `/etc/machine-id` made systemd apply its preset policy on first boot
  and re-enable `systemd-networkd` and `systemd-networkd-wait-online.service`;
  with no NIC the wait timed out. The installer now runs
  `systemd-machine-id-setup` in the target and masks the networkd units, and
  `831c504` proved `0 loaded units listed.` on BIOS, UEFI and lite UEFI. Keep
  both steps and keep the partition wait: removing it reintroduces the UEFI
  `mkfs.fat` race.
- **`install_dir` coupling.** `iso/profile/profiledef.sh` sets
  `install_dir="halcora"`, and `iso/overlay/usr/local/bin/halcora-install`
  hard-codes `/run/archiso/bootmnt/halcora/x86_64/airootfs.sfs`. A CI check fails
  when they disagree.
- **Erase-disk only.** `halcora-install` wipes the disk the user names. A test
  machine holding another OS is at risk.
- **No NVIDIA path.** The live session uses nouveau; the RTX 2060 target machine
  will not have the proprietary driver (ADR-16); `chwd` is not implemented.
- **Plasma style recolour is partial.** It changes 79 of 120 `.svgz` files and
  the accent in 69; 41 files and Breeze base colours remain, and Kvantum's SVG
  shapes are still Fluent's. If the accent matches zero files, the package build
  fails; if no mapped literal matches at all, the style is skipped with a log
  note and Plasma falls back to Breeze.
- **Existing Plasma installs have no Halcora wallpaper.**
  `install-existing-plasma.sh` does not install `halcora-branding`;
  `halcora-layout` sets the wallpaper only if the file exists.
- **Welcome Center stays installed.** The fix is a pre-seeded
  `~/.config/plasma-welcomerc` in the live account and `/etc/skel`; verified on
  `86c91e3` full and lite and on the installed `831c504` systems (no dialog).
- **No trademark search** has been done on the name. `docs/LEGAL.md`.

## Failure history (kept short)

1. `./iso/build.sh` exited 126: the executable bit does not survive checkout.
   Fixed by invoking `bash ./iso/build.sh`.
2. The ISO build failed because `syslinux` was missing from the package list.
   Fixed in `33fee82`.
3. The `Check` workflow failed in twelve seconds on `error: target not found:
   archlinux-keyring` — `archlinux:latest` ships no pacman databases. Fixed by
   syncing first.
4. ISO runs 11–15 (2026-12-27) failed in "Build Halcora packages";
   `e13c4f4` created the Kvantum and desktop-theme parent directories.
5. The Plasma style recolour's original map matched only 14 of 120 `.svgz` files
   and left Breeze's blue accent in 69. Fixed on 2026-12-30 by mapping the
   literals actually present in the pinned Fluent-kde tree and failing the build
   when the accent matches nothing.
6. First boot (`3657967`, 2026-12-30) found KDE Welcome Center covering the
   first-run dialog and a plain white background. Fixed in `86c91e3` with
   pre-seeded `plasma-welcomerc`.
7. Second boot (`f3e282a`, 2026-12-30) found Welcome Center still covering the
   dialog, the Fluent layout's `/home/vince/...` wallpaper path leaving the
   stock KDE flower, and ungenerated `en_US.UTF-8` producing Qt locale warnings.
   Fixed in `86c91e3` with `scripts/rewrite-layout-wallpaper` plus the
   post-layout wallpaper call, and `LANG=C.UTF-8`.
8. First install run (full `86c91e3` ISO, 2026-12-30) printed `Halcora is
   installed on /dev/vda.` but the disk stopped at `grub>`: archiso had left the
   kernel on the ISO, so `/boot` held only `grub/`, no initramfs was built for
   the target, and `grub.cfg` had no Linux entry. Fixed in `e4c51f7` (copy
   kernel, remove `archiso.conf`, `mkinitcpio -P`, assert the Linux entry, copy
   live `~/.config`). The rebuilt `e4c51f7` full ISO installed and rebooted, but
   its installed system left `systemd-networkd-wait-online.service` failed.
9. `7ee0d10` fixed the failed unit (fresh machine-id + networkd masks) and BIOS
   install on its full ISO was clean, but the **first UEFI attempt failed** on
   that build: after sfdisk created `/dev/vda1`/`/dev/vda2`, `lsblk` ran before
   udev exposed them, the ESP path was empty, and `mkfs.fat` printed `unable to
   open : No such file or directory`. Fixed in `831c504` with `udevadm settle`
   and a retry `lsblk` loop, then proved on UEFI and lite UEFI.

## The installer is ours now (ADR-17)

`iso/overlay/usr/local/bin/halcora-install` is a bash script over Arch base
tools (`sfdisk`, `mkfs.*`, `unsquashfs`, `arch-chroot`, `grub-install`,
`genfstab`). It removes the live leftovers itself: `live.conf`, `autologin.conf`,
the polkit rule, the logind drop-in, the installer desktop entry and scripts,
the live SDDM drop-in, `/home/live`, the `live:` account lines, the old
`/etc/machine-id` and `/var/lib/dbus/machine-id`; it then generates a fresh
machine ID and masks the networkd units in the target. Calamares is gone from
`iso/`; the `Check` workflow fails if it returns there. Its `/etc/calamares`
branding files survive only inside `halcora-branding`, which is in the image and
has been booted and installed.

**Proven on three installs, not finished.** The `831c504` full ISO installed to
blank 20 GiB QEMU disks on BIOS/syslinux and on UEFI/OVMF, and the lite ISO on
UEFI/OVMF; all three rebooted alone to the installed desktop with
`systemctl --failed` clean. Real hardware, Secure Boot, a named UEFI NVRAM entry
and install-alongside are still open. `docs/TESTING.md` covers how to report an
install.
