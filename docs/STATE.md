# State

**The single file that answers "where are we?".** Verified facts only, with the
date and commit they were verified at. Update this at the end of every session.

If you are an agent reading this and the numbers look stale, re-verify them with
the commands in `docs/HANDOFF.md` before trusting them.

    Last verified: 2026-12-30
    Commit:        a44e8ef (fix round: macOS layout, 120/120 Plasma style recolour, clock, named UEFI NVRAM entry, migrate wiring, Halcora.exe; built and booted in QEMU)
    Last green ISO: run 52801478216, 2026-12-30, push on a44e8ef (published 2026.12.30)
    Last green Check: run 52801478044, 2026-12-30, a44e8ef
    Last green Windows app: run 52800863772, 2026-12-30, 5c3e509 (windows/ unchanged in a44e8ef)
    Last green Pages: run 52801476793, 2026-12-30, a44e8ef (index.html untouched)
    Verified by:   GitHub Actions API, releases API, os-kit QEMU/KVM BIOS and UEFI boots and installs, repository files
    First boot:    2026-12-30, QEMU/KVM, full 2026.12.30 ISO -> live Plasma + first-run + Windows layout
    Booted by anyone: YES — QEMU/KVM only (live full and lite from a44e8ef on BIOS, live full from a44e8ef on UEFI/OVMF; installed full from a44e8ef on UEFI; installed full from 831c504 on BIOS and UEFI, lite from 831c504 on UEFI; earlier live boots 3657967, f3e282a, 86c91e3, 831c504)
    Install completed by anyone: YES — QEMU/KVM only, BIOS and UEFI/OVMF (full + lite); systemctl --failed prints 0 loaded units listed.

---

## What actually exists

- **Repository**: https://github.com/Ron-warrior/halcora — public, GPL-3.0-or-later,
  default branch `main`. Project site: https://ron-warrior.github.io/halcora/
  (GitHub Pages' built-in builder serves `index.html` from `main`). The docs-only
  commits for the 831c504 proof and the a44e8ef fix round do not touch
  `index.html`, so the live page stays the same; Pages may still run a build
  because docs changed.
- **Fix round on `a44e8ef` (2026-12-30, QEMU 8.2.2/KVM via os-kit
  `bin/qemu-boot.py`, no NIC, no sound, fresh OVMF vars per boot):** every run
  used the published `a44e8ef` assets after `sha256sum -c SHA256SUMS` passed.
  - **macOS layout (`23a69cc`):** live full ISO on BIOS. After the Windows
    first-run answers (`18:02` / `30 12 2026` in the taskbar at 1280x800),
    `halcora-layout macos` gave a top bar (kickoff, Global Menu app menu, tray,
    clock), no bottom taskbar and a bottom-centre floating dock; Dolphin and
    Konsole opened with red/yellow/green buttons at the top left and the app
    menu in the top bar. `kreadconfig6` printed `ButtonsOnLeft=XIA` and
    `LookAndFeelPackage=org.halcora.lookandfeel.macos`. Captures:
    `docs/boot-proof/halcora-2026.12.30-fix-macos-01..04-*.png`.
  - **Plasma style recolour (`8f9317c`):** the package build changes 120 of 120
    `.svgz` files, leaves none of the mapped Breeze literals and puts the
    accent blue in 85 files (also checked independently against the pinned
    Fluent-kde tree). Live full ISO on BIOS: Windows layout at 1280x800, and
    after `kscreen-doctor output.Virtual-1.mode.1920x1080@60` at 1920x1080 with
    the launcher open. Captures:
    `docs/boot-proof/halcora-2026.12.30-fix-theme-01..04-*.png`. Colour-literal
    mapping only: the shapes are still Fluent's.
  - **Clock (`ba14f97`):** the Windows taskbar showed `18:02` / `30 12 2026` at
    1280x800 (also `18:07`, `18:12`, `18:16`, `18:22` in other runs). Fluent's
    Plasma 5 `org.kde.plasma.splitdigitalclock` and `win7showdesktop` are
    rewritten to `org.kde.plasma.digitalclock` and `showdesktop`.
  - **Lite ISO on BIOS:** the released lite image booted with the SeaBIOS
    syslinux menu (serial log 3,982 bytes), reached the live desktop with
    Windows chosen, and reported `NAME="Halcora"`, `IMAGE_ID=halcora-lite`,
    `IMAGE_VERSION=2026.12.30`. Captures:
    `docs/boot-proof/halcora-2026.12.30-fix-lite-bios-01..03-*.png` and
    `halcora-2026.12.30-fix-lite-bios-serial.log`.
  - **Full ISO on UEFI/OVMF and named NVRAM entry (`99600bb`):** the
    systemd-boot menu showed the default entry, (NVIDIA), speech, (NVIDIA)
    speech and firmware interface with a countdown; `efibootmgr -v` before
    install listed `Boot0000* UiApp` and `Boot0001* UEFI QEMU DVD-ROM` and no
    Halcora entry. The installer ran on a blank 20 GiB virtio disk (`vda`,
    `vda`, `Halcora Tester`, `tester`, `halcora2026` twice) and printed
    `Halcora is installed on /dev/vda.`; `efibootmgr -v` in the same live
    system then showed `BootOrder` with the new entry first and
    `Boot0008* Halcora HD(1,GPT,...)/File(\EFI\Halcora\grubx64.efi)`. The
    installed disk booted alone with fresh OVMF vars (removable fallback)
    through SDDM (Halcora Tester) to the installed desktop with the clock and
    `systemctl --failed` printing `0 loaded units listed.` Captures:
    `docs/boot-proof/halcora-2026.12.30-fix-uefi-01..08-*.png` and
    `halcora-2026.12.30-fix-uefi-serial.log`.
  - **Importer (`ad42477`):** `/usr/bin/halcora-migrate`, `/usr/bin/halcora-import`
    and `/usr/share/applications/halcora-import.desktop` exist; `halcora-migrate
    --help` prints usage, and `halcora-import` in the live session opened a
    Konsole that printed `No NTFS partition found` (polkit allowed it).
    Captures: `docs/boot-proof/halcora-2026.12.30-fix-migrate-01..02-*.png`.
  - Full notes: `docs/boot-proof/halcora-2026.12.30-fix-notes.md`.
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
  and installed boots on both firmware types. The macOS layout is now a
  serialized Plasma 6 layout script (`halcora-macos-layout.js`): top bar
  (kickoff, app menu, tray, clock), bottom floating dock (`icontasks`),
  `layoutdefaults` with `ButtonsOnLeft=XIA`; it was applied with
  `halcora-layout macos` in the `a44e8ef` live boot on BIOS (top bar, menu bar,
  dock, red/yellow/green buttons on the left). It has not been tried on an
  existing Arch Plasma desktop or real hardware.
  - `halcora-theme-hyperos` depends on `kvantum`, ships the two colour schemes,
    Aurorae decoration, Kvantum light/dark configs and SVGs, the global
    `/etc/xdg/Kvantum/kvantum.kvconfig` selecting `HalcoraHyperOS`, and the
    Plasma style recolour: since `8f9317c` all 120 `.svgz` files of the pinned
    Fluent-kde tree change, none of the mapped Breeze literals remain and the
    accent blue is in 85 files; the build asserts the count, the change, the
    leftovers and the accent. Colour literals only: Kvantum and Plasma shapes
    are still Fluent's. Not a pixel-level audit.
  - `halcora-defaults`, `halcora-layout`, `halcora-first-run`,
    `halcora-migrate` (wired to the app menu through `halcora-import.desktop`,
    live polkit rule updated; ran in the `a44e8ef` live session and printed
    `No NTFS partition found`; copying from NTFS is untested),
    `halcora-branding` (verified in live and installed boots: `NAME="Halcora"`,
    `ID=halcora`, `IMAGE_ID=halcora-full` or `halcora-lite`,
    `IMAGE_VERSION=2026.12.30`, Halcora wallpaper path; the Discover featured
    listing has not been loaded and wallpaper picker metadata was not audited),
    `halcora-icons-fluent`, `halcora-icons-whitesur` (Apple logo excluded),
    `halcora-cursors-whitesur`.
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
    builds the initramfs, installs GRUB (BIOS; on UEFI first with
    `--target=x86_64-efi --bootloader-id=Halcora` for a named NVRAM entry, then
    `--removable` as the fallback), removes live-session leftovers, sets a fresh
    `/etc/machine-id` in the target (`systemd-machine-id-setup` after removing
    old target machine-id and `/var/lib/dbus/machine-id`), masks
    `systemd-networkd.service`, `systemd-networkd.socket` and
    `systemd-networkd-wait-online.service` in the target, and fails if
    `grub.cfg` has no Linux entry. Proven on `831c504`: full ISO on BIOS, full
    ISO on UEFI, lite ISO on UEFI (three clean installs, three clean reboots);
    on `a44e8ef`: full ISO on UEFI with `Boot0008* Halcora` in `efibootmgr -v`
    and a clean `systemctl --failed` on the installed disk.
  - Two live UEFI boot entries: default (nouveau) and a copy with
    `module_blacklist=nouveau,nouveau_drm nouveau.modeset=0` (ADR-8).
  - `Check` workflow (`check.yml`) validates package names, duplicates, lite
    shorter than full, shell/PKGBUILD syntax, layout ids, colour schemes, palette
    rule, JSON/SVG, featured listing, package/image list agreement, the
    section-scoped `name=` rewrite, Kvantum selection, decoration name,
    `install_dir` vs installer, Welcome Center pre-seeding, layout wallpaper
    rewrite, the Plasma 6 widget names in both layouts (clock, app menu, dock)
    and `ButtonsOnLeft=XIA`, and that Calamares is gone. Green at `a44e8ef`,
    run `52801478044`.
- **Downloadable ISO**, published as a moving `prealpha` pre-release, built from
  `a44e8ef` (release updated 2026-12-30T17:54:33Z; body starts `Built from
  a44e8ef73d6cf2eb7f3ec28b4ff906ab48aceb5b.`):
  - `halcora-full-2026.12.30-x86_64.iso` — **1,992,196,096 bytes** (1.86 GiB),
    SHA-256
    `dd94cfc64e0531b52870cff29b9b0ac0aa43ba5463f9907ea8a5d17b0e3e274d`;
    verified against `SHA256SUMS` (`sha256sum -c` OK); booted live on BIOS and
    UEFI/OVMF, installed and rebooted on UEFI/OVMF.
  - `halcora-lite-2026.12.30-x86_64.iso` — **1,549,041,664 bytes** (1.44 GiB),
    SHA-256
    `6f8431f5d9e6eccdb3de94f40e18f53ef374ec5e4bf6ecd750ccb011d977812a`;
    verified against `SHA256SUMS` (`sha256sum -c` OK); booted live on BIOS.
  - `SHA256SUMS` — 202 bytes, SHA-256
    `8b6959af7c87e51bf9537e82f56f340d26abd3870a408278c61c25d6a8b2969d`.
  - `Halcora.exe` — 65,877,912 bytes, SHA-256
    `a82fd68a65353527762ea49677f24f787bfd54a2f68d54793b0c82956952d8c4`, built
    from the `windows/` code at `2b9431b`/`5c3e509` by run `52800863772`
    (success; `windows/` did not change in `a44e8ef`).
  - Previous build `831c504`: full `d3193b72...` (1,992,196,096 bytes), lite
    `7002a89f...` (1,549,041,664 bytes), `SHA256SUMS` `8ef724db...`,
    `Halcora.exe` 65,877,761 bytes `2817443f...`; installed and rebooted on
    BIOS and UEFI/OVMF (full) and UEFI/OVMF (lite).
  - Release body/asset history: `86c91e3` live-only; `e4c51f7` fixed install and
    was proved on BIOS only; `7ee0d10` added machine-id/networkd masks and
    proved on BIOS; `831c504` added the UEFI partition wait and proved on BIOS,
    UEFI and lite UEFI; `5c3e509`/`a44e8ef` added the fix round and proved as
    recorded above.
- **Windows launcher** (`windows/Halcora.Launcher/`, C# WinForms, .NET 8,
  self-contained single file): CI builds `Halcora.exe`, runs `--self-test`,
  checks the fallback `Halcora-VM.ps1` parses and its `-ShowCommand` output,
  and attaches the executable to `prealpha` with `gh release upload --clobber`.
  Last green 2026-12-30 (`5c3e509`, run `52800863772`); the asset was updated
  2026-12-30T17:20:08Z (65,877,912 bytes, SHA-256 `a82fd68a...`). **Never
  double-clicked on Windows.** `windows/Halcora-VM.ps1` is the PowerShell
  fallback; it has not been run end to end (CI checks its parse and
  `-ShowCommand`).
- **Project site** `index.html`: browser preview (v86, 32-bit Buildroot Linux
  from jsDelivr) plus the sizing-rule mirror with five self-check cases. Not
  Halcora in a browser. Not edited in the 831c504 or a44e8ef commits.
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
marker and layout/theme/wallpaper kept on the installed desktop. On the
`a44e8ef` build: live full on BIOS and UEFI/OVMF and lite on BIOS; the Windows
clock shows at 1280x800; `halcora-layout macos` applies the macOS layout; the
Plasma style recolour covers all 120 files and was seen at 1280x800 and
1920x1080; the full ISO installed on UEFI/OVMF, `efibootmgr -v` then shows
`Boot0008* Halcora`, and the installed disk boots alone with `systemctl
--failed` → `0 loaded units listed.`; `halcora-import` started in the live
session and printed `No NTFS partition found`.

Everything below is still genuinely untested or open:

- **Booting from the named entry / read-only efivars:** the named `Halcora`
  entry was proved with `efibootmgr -v` in the live system after install; the
  installed disk boot used fresh OVMF variables and the removable fallback. A
  firmware that only boots the named entry, and writing the entry to read-only
  efivars, are untested.
- **Real hardware and Secure Boot:** untested; images are unsigned, all runs
  used Secure Boot off. NVIDIA/`chwd` is not implemented.
- **Network with a real link and sound:** untested (no NIC, no sound device).
  NetworkManager is enabled; networkd is masked.
- **The macOS layout** on real hardware and on an existing Arch Plasma desktop
  (`install-existing-plasma.sh`); the live macOS layout was seen only in QEMU.
- **Installing the lite ISO on BIOS/syslinux:** the lite ISO booted live on
  BIOS; its install was tested on UEFI only.
- **The `copytoram` squashfs path and live-device recovery** added in `e4c51f7`:
  not exercised by `-cdrom` runs.
- **The store listing in Discover**; **the Halcora wallpaper picker metadata** in
  System Settings; opening KDE Welcome Center by hand (it stays installed and
  simply did not auto-open).
- **`Halcora.exe`** never opened by a person; `Halcora-VM.ps1` never run end to
  end; **`halcora-migrate`** never copied from a real NTFS disk;
  **`install-existing-plasma.sh`** never run.
- **Install-alongside:** not supported; disk is erased.
- **Live screen lock:** Plasma locks the live screen after about five minutes
  idle and the `live` account has no password (the lock screen answers
  `Unlocking failed`). `Autolock=false` in `~/.config/kscreenlockerrc` and HMP
  `mouse_move` nudges did not stop it; typing a character every 70 s into a
  second window did. The final UEFI run's second Meta → `konsole` search opened
  Kate, which covers the middle of the installer-done screenshot; the clean
  `efibootmgr -v` shot follows it. Not fixed in the image.
- **Cosmetic:** the Plasma and Kvantum theme shapes are still Fluent's (colours
  only), the macOS dock shows only running windows (no pinned launchers), and
  the 1920x1080 proof opened the launcher at the left edge.

## The next blockers

1. **Real hardware test** (10700F / RTX 2060 target), including network with a
   real link, sound, a real Windows disk for the installer path, Secure Boot
   off; then `chwd`/NVIDIA work (ADR-16). Booting from the named `Halcora` entry
   (not the removable fallback) and read-only efivars also need hardware.
2. **Untested paths:** macOS layout on real hardware and on an existing Arch
   Plasma desktop, lite install on BIOS, `copytoram`, Discover listing,
   wallpaper picker, `Halcora.exe` on Windows, `halcora-migrate` from a real
   NTFS disk, `install-existing-plasma.sh`, install-alongside research.
3. **Theme shapes:** the Plasma style and Kvantum SVGs are still Fluent's
   shapes with HyperOS colours; the macOS dock has no pinned launchers.
4. **Live screen lock:** the live session locks after five minutes idle and has
   no password to unlock with; decide whether the live image should disable
   autolock.

## Live hazards, with numbers

- **2 GiB release limit.** Full ISO from `a44e8ef`: 1,992,196,096 bytes against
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
- **Plasma style recolour maps colour literals only.** Since `8f9317c` all 120
  `.svgz` files change and the mapped Breeze literals are gone, but the shapes
  are still Fluent's, as are Kvantum's SVG shapes. The package build fails when
  the file count, the changed count, a leftover mapped literal or the accent
  does not match.
- **Live screen lock.** KDE locks the live screen after about five minutes idle
  and the live account has no password; long unattended operations (the
  installer copy) lock the screen. Writing `Autolock=false` to
  `~/.config/kscreenlockerrc` and HMP `mouse_move` nudges did not stop it;
  typing a character every 70 s into a second window did. Users who start the
  install and walk away will meet the lock screen.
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
10. The first Check run on `5c3e509` failed because the new `packages/README.md`
    note contained an accent hex literal, which the palette guard rejects
    outside the theme package; `a44e8ef` says "accent blue" instead. Check run
    `52801478044` is green on `a44e8ef`.
11. The first two UEFI install proof runs on `a44e8ef` lost their late
    screenshots to the live screen lock; the installer had finished and the
    installed disk booted cleanly, but the screenshots showed the lock screen
    or a blank display. Shift key presses, `Autolock=false` in
    `kscreenlockerrc` and HMP `mouse_move` nudges did not reset the idle timer.
    The third run typed a character every 70 s into a second window; the
    session stayed unlocked and captured the installer end and the named
    `Halcora` entry. In that run the second Meta → `konsole` search opened
    Kate, which covers the middle of the installer-done screenshot.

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

**Proven on four installs, not finished.** The `831c504` full ISO installed to
blank 20 GiB QEMU disks on BIOS/syslinux and on UEFI/OVMF, and the lite ISO on
UEFI/OVMF; the `a44e8ef` full ISO installed on UEFI/OVMF and added the named
`Halcora` NVRAM entry. All four rebooted alone to the installed desktop with
`systemctl --failed` clean. Real hardware, Secure Boot, booting from the named
entry itself and install-alongside are still open. `docs/TESTING.md` covers how
to report an install.
