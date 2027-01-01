# Halcora

[![Check](https://github.com/Ron-warrior/halcora/actions/workflows/check.yml/badge.svg)](https://github.com/Ron-warrior/halcora/actions/workflows/check.yml)
[![ISO](https://github.com/Ron-warrior/halcora/actions/workflows/iso.yml/badge.svg)](https://github.com/Ron-warrior/halcora/actions/workflows/iso.yml)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue)](LICENSE)

A Linux desktop distribution built on Arch Linux and KDE Plasma 6. It looks like
Xiaomi HyperOS, uses a **Windows-style layout by default**, and offers a
**macOS-style layout as an option**. It is made for people arriving from
Windows.

**[Download the prealpha ISO](https://github.com/Ron-warrior/halcora/releases/tag/prealpha)**
· **[Try the look on your Arch desktop](#already-on-kde-plasma)**
· **[Report an issue](https://github.com/Ron-warrior/halcora/issues/new/choose)**
· **[Contributing](CONTRIBUTING.md)**

> **Status: prealpha. The 2026.12.30 images boot, install and reboot in QEMU/KVM on BIOS and UEFI/OVMF.**
> On 2026-12-30 the images built from `a44e8ef` were booted live in QEMU/KVM
> (full on **BIOS** and **UEFI/OVMF**, lite on **BIOS**): the Windows taskbar
> clock shows text at 1280x800, `halcora-layout macos` applies a top bar with
> app menu, a bottom dock and left-side window buttons, and the Plasma style
> recolour covers all 120 files (seen at 1280x800 and 1920x1080). The full ISO
> installed to a blank disk on **UEFI/OVMF**, `efibootmgr` shows a named
> **Halcora** NVRAM entry, and the installed disk boots alone. Earlier, the
> images built from `831c504` were installed to blank disks and rebooted on
> **BIOS** and **UEFI/OVMF** (full) and **UEFI/OVMF** (lite), reaching the
> installed Plasma 6 Wayland desktop with the Windows layout, Halcora
> wallpaper, Kvantum widgets and HyperOS-light colours kept, no live leftovers,
> and `systemctl --failed` → `0 loaded units listed.` Real hardware, Secure
> Boot, network with a real link, sound, `Halcora.exe` on Windows and
> `halcora-migrate` on a real NTFS disk are untested. Real captures and the
> full reports are in [docs/boot-proof/](docs/boot-proof/README.md).

![The macOS layout applied in the live session, 2026-12-30](docs/boot-proof/halcora-2026.12.30-fix-macos-03-dolphin-buttons-menu.png)

*Live 2026.12.30 full image from `a44e8ef` on BIOS, after
`halcora-layout macos`: the top bar with the app menu, red/yellow/green
buttons on the left of Dolphin, and the dock at the bottom. The before
capture, the Windows taskbar clock at 1280x800, the recoloured theme at
1280x800 and 1920x1080, the UEFI install with its named NVRAM entry and the
lite BIOS boot are in `docs/boot-proof/`.*

---

## What Halcora is

Halcora keeps the habits you already have from Windows and skins them with a
HyperOS-style surface:

- **Windows layout by default** — taskbar, Start-style launcher, tray, window
  snapping, double-click, window buttons on the right, and a taskbar clock
  with time and date. It applied in the 2026-12-30 QEMU live boots and in the
  installed systems from `831c504` (full on BIOS and UEFI, lite on UEFI); on
  the `a44e8ef` build the clock shows at 1280x800.
- **macOS layout one command away** — top bar with the app menu and clock, a
  bottom dock, window buttons on the left, applied with `halcora-layout macos`.
  Applied in the 2026-12-30 QEMU live boot of `a44e8ef`.
- **One HyperOS surface over both** — light and dark colour schemes, an Aurorae
  window decoration, a Kvantum theme with the light and dark configs recoloured,
  a Plasma style recolour covering all 120 files of the pinned Fluent-kde tree,
  icons, cursors, and one accent blue. Seen on the Windows layout at 1280x800
  and 1920x1080 and with the macOS layout in the 2026-12-30 QEMU live boots.
  The shapes are still Fluent's; only the colours are HyperOS.
- **One question at first login** — Windows or macOS? That is the whole wizard.
  It showed directly on first login in the 2026-12-30 QEMU boots of both tiers
  and on the installed `831c504` systems.
- **A read-only Windows file importer** — `halcora-migrate` copies Documents,
  Desktop, Downloads, Pictures, Music and Videos from a Windows profile and
  never writes to the Windows disk. It has a desktop entry, **Import Files
  from Windows** (`halcora-import`). It was started in the 2026-12-30 live
  session, where it reported `No NTFS partition found`; copying from a real
  NTFS disk is untested.
- **Halcora identity** — `/etc/os-release`, two vector wallpapers and a Discover
  featured listing, installed by `halcora-branding`. `/etc/os-release` and the
  Halcora wallpaper were verified in the 2026-12-30 QEMU live and installed
  boots.

It is not a new kernel, compositor or package manager. It packages what Plasma
already does well instead of rebuilding it.

It is aimed at one person: a Windows user who can install software and manage
files, has never opened a terminal, and does not want to learn an operating
system. [docs/VISION.md](docs/VISION.md) has the full picture.

## Try it

### Download the prealpha ISO

The [`prealpha` release](https://github.com/Ron-warrior/halcora/releases/tag/prealpha)
carries two images, `Halcora.exe` for Windows, and `SHA256SUMS`:

| Image | For | Size (2026.12.30 build) |
|---|---|---|
| `halcora-full-2026.12.30-x86_64.iso` | A desktop: 8 GB RAM or more, 4 cores, discrete or recent integrated GPU | 1.86 GiB (1.99 GB) |
| `halcora-lite-2026.12.30-x86_64.iso` | A budget laptop: 4 GB RAM, 2 cores, integrated graphics | 1.44 GiB (1.55 GB) |

The `prealpha` tag is a moving pre-release: each build replaces the images
under the same tag. The current 2026.12.30 pair was built from `a44e8ef` and
booted live in QEMU/KVM on **BIOS** (full and lite) and **UEFI/OVMF** (full);
the full image was installed to a blank disk on **UEFI/OVMF** with a named
Halcora NVRAM entry. Earlier builds from `831c504` were installed and rebooted
on **BIOS** and **UEFI/OVMF** (full) and **UEFI/OVMF** (lite).
`docs/boot-proof/` names the exact asset names, sizes and SHA-256 hashes.
Check the release body for the commit it was built from.

The full image carries Plasma, KDE applications (Dolphin, Kate, Ark, Gwenview,
Okular, KCalc, Konsole), Discover with Flatpak, Firefox, printing and Bluetooth.
The lite image carries the same Plasma desktop, theme, layouts and installer,
without Discover, Flatpak, Firefox, printing, Bluetooth or the extra KDE apps
(Dolphin, Kate, Ark and Konsole remain). Both tiers include Kvantum.

Verify the download against `SHA256SUMS` on the release page before writing it
to a USB stick (Rufus in **DD mode**).

**Never install this on a machine you care about.** The installer erases the
whole disk you name, after you type its name to confirm. It is erase-disk only,
with no install-alongside path. Four QEMU installs are recorded in
`docs/boot-proof/` (on `831c504`: full on BIOS, full on UEFI/OVMF, lite on
UEFI/OVMF; on `a44e8ef`: full on UEFI/OVMF); there is no hardware install yet.

### Run it on Windows

`Halcora.exe` from the same release runs the image in a QEMU window without
changing your Windows installation. On first run it installs QEMU with `winget`
if QEMU is missing, downloads the image and checks it against `SHA256SUMS`.
See [windows/README.md](windows/README.md) for the exact steps, the PowerShell
fallback and what to do if QEMU will not install. It has never been
double-clicked; the first report is welcome.

### Already on KDE Plasma?

You do not need the ISO to see the Halcora look. On Arch Linux with KDE Plasma 6
running, as your normal user:

    sudo pacman -S --needed base-devel git
    git clone https://github.com/Ron-warrior/halcora
    cd halcora
    bash packages/install-existing-plasma.sh win     # or: macos

That builds and installs the seven desktop packages (both layouts, both icon
themes, the cursors, the HyperOS palette and decoration, and the `halcora-layout`
switcher). `halcora-theme-hyperos` depends on `kvantum`, installs the
`HalcoraHyperOS` Kvantum theme and selects it globally. Switch layouts with
`halcora-layout win` or `halcora-layout macos`; list installed Global Themes with
`halcora-layout --list`. To remove them:

    sudo pacman -Rns halcora-layout halcora-lookandfeel-win halcora-lookandfeel-macos \
      halcora-icons-fluent halcora-icons-whitesur halcora-cursors-whitesur \
      halcora-theme-hyperos

Then pick your old Global Theme again. `kvantum` can be removed too if nothing
else uses it.

**Honest limit:** CI builds these packages from this repository on every ISO
build, and the 2026-12-30 QEMU live boots (build `a44e8ef`) confirmed the
Windows layout with its clock at 1280x800, the macOS layout applied with
`halcora-layout macos`, the Halcora wallpaper and the recoloured Plasma style
at 1280x800 and 1920x1080; the installed systems from `831c504` confirmed the
Windows layout, `widgetStyle=kvantum` and the HalcoraHyperOS colour scheme.
The packages have not been tried on an existing Arch Plasma desktop, and the
macOS layout is proved only in the QEMU live session. Also,
`install-existing-plasma.sh` does not install `halcora-branding`, so
`/usr/share/wallpapers/Halcora/...` is absent there and `halcora-layout`
leaves the current wallpaper alone instead of failing. If something fails, the
error says where; an issue with that message is a real contribution.

### NVIDIA graphics and Secure Boot

- **NVIDIA:** the image uses nouveau by default and has a second UEFI entry
  that only blacklists nouveau. No proprietary NVIDIA driver ships, `chwd` is
  not in the image or the installer, and the RTX 2060 target has never booted
  Halcora. [docs/NVIDIA.md](docs/NVIDIA.md) describes the planned `chwd` path
  for single-GPU and hybrid graphics, and the manual steps you can try now.
- **Secure Boot:** the ISO and its bootloader are unsigned, so firmware with
  Secure Boot on refuses to boot it. [docs/SECURE-BOOT.md](docs/SECURE-BOOT.md)
  explains what that means, how to enrol your own key, and what a signed build
  would need.

## What works today, and what is coming

**Observed on 2026-12-30 (QEMU/KVM, BIOS/syslinux and UEFI/OVMF):**

- **Fix round (`a44e8ef`, all boots via os-kit `bin/qemu-boot.py`):** the
  released assets matched `SHA256SUMS`.
  - **macOS layout:** in the live full ISO on BIOS, after the Windows first-run
    answers, `kreadconfig6` showed `LookAndFeelPackage=org.halcora.lookandfeel.macos`
    and the taskbar clock read `18:02` / `30 12 2026` at 1280x800.
    `halcora-layout macos` then gave a top bar (kickoff, Global Menu app menu,
    tray, clock), no bottom taskbar, a bottom-centre floating dock, and
    red/yellow/green buttons at the top left of Dolphin and Konsole;
    `ButtonsOnLeft=XIA`.
  - **Plasma style recolour:** the package build changes all 120 `.svgz` files
    of the pinned Fluent-kde tree, removes every mapped Breeze literal and puts
    the accent blue in 85 files; the live Windows layout at 1280x800 and (after
    `kscreen-doctor output.Virtual-1.mode.1920x1080@60`) at 1920x1080 shows the
    recoloured shell, launcher icons and tray. Shapes remain Fluent's.
  - **Lite ISO on BIOS:** the released lite image booted with the SeaBIOS
    syslinux menu, reached the live desktop (Windows chosen) and reported
    `IMAGE_ID=halcora-lite`, `IMAGE_VERSION=2026.12.30`.
  - **Full ISO on UEFI/OVMF and named NVRAM entry:** the systemd-boot menu
    (default, NVIDIA, speech, NVIDIA speech, firmware interface; countdown)
    appeared; before install `efibootmgr -v` showed no Halcora entry. The
    installer wrote the disk and printed `Halcora is installed on /dev/vda.`;
    `efibootmgr -v` in the same live system then showed `BootOrder` starting
    with the new entry and `Boot0008* Halcora HD(1,GPT,...)/File(\EFI\Halcora\grubx64.efi)`.
    The installed disk booted alone with fresh OVMF vars to the installed
    desktop and `systemctl --failed` printed `0 loaded units listed.`
  - **Importer:** `/usr/bin/halcora-migrate`, `/usr/bin/halcora-import` and
    `/usr/share/applications/halcora-import.desktop` exist; `halcora-migrate
    --help` prints usage, and `halcora-import` in the live session opened a
    Konsole that printed `No NTFS partition found` (polkit allowed it).
- **Live (`86c91e3` on BIOS; `831c504` on BIOS, UEFI/OVMF and lite UEFI):** the
  SeaBIOS syslinux menu and the OVMF systemd-boot menu (default entry plus the
  **(NVIDIA)** entry, 15 s countdown) appeared and auto-booted the default
  entry. The live KDE Plasma 6 Wayland desktop appeared in about 100–130 s
  (full) and 105–125 s (lite); SDDM autologged in the `live` account. On first
  login Halcora's first-run dialog asked **Windows or macOS?** directly, with
  **no KDE Welcome Center** over it, on BIOS and UEFI and on both tiers.
  Choosing Windows and saying No to the MiSans dialog applied the
  Windows-style taskbar, the Halcora wallpaper (`halcora-light.svg`) and the
  HyperOS-light shell. `/etc/os-release` reported `NAME="Halcora"`,
  `ID=halcora`, `IMAGE_ID=halcora-full` (or `halcora-lite`), `IMAGE_VERSION=2026.12.30`;
  `kreadconfig6` reported `widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight`
  and Plasma theme `HalcoraHyperOS`; the locale was `C.UTF-8` with no Qt locale
  warning.
- **Install and installed boot (`831c504`, full on BIOS and UEFI/OVMF, lite on
  UEFI/OVMF):** with a blank 20 GiB virtio disk attached, **Install Halcora**
  on the live desktop asked for a disk (`vda`, typed twice), a name (`Halcora
  Tester`), a username (`tester`) and a password (twice). It partitioned the
  disk (BIOS: one bootable partition; UEFI: GPT with a 512 MiB EFI System
  partition and an ext4 root), formatted, unpacked the live system, built the
  initramfs, installed GRUB (`Installing for i386-pc platform.` on BIOS;
  `Installing for x86_64-efi platform. Installation finished. No error
  reported.` on UEFI) and printed `Halcora is installed on /dev/vda.` Each disk
  then booted alone with no ISO attached: GRUB (`Booting 'Halcora Linux'`, or
  the GRUB menu entry `Halcora Linux` on UEFI) and SDDM (`Halcora Tester`) to
  the installed Plasma 6 Wayland desktop. On all three, **`systemctl --failed`
  printed `0 loaded units listed.`** (`failed count: 0`, `preset lines: 0`, a
  fresh 32-hex `/etc/machine-id`, and `masked` for all three networkd units;
  `journalctl -b -p err` showed only the KVM host line `virt/tdx: TDX not
  supported by the host platform`). The installed desktop kept the Windows
  layout, Halcora wallpaper, `widgetStyle=kvantum`,
  `ColorScheme=HalcoraHyperOSLight`, Plasma theme `HalcoraHyperOS` and the
  `first-run-done` marker from the live session, with no first-run dialog.
  `/boot` holds `vmlinuz-linux` and `initramfs-linux.img`; `/boot/efi` on UEFI
  holds `EFI/BOOT/BOOTX64.EFI`; root's shell is `/usr/bin/bash`; `tester` is in
  `network video storage audio wheel`; `sudo` works; the `live` account, live
  sysusers file, polkit rule and SDDM autologin are gone;
  `/etc/sddm.conf.d/10-halcora.conf` sets only `NumLock=on` and `Theme
  Current=breeze`. Those `831c504` installs ran `grub-install --removable`
  only and had no named "Halcora" entry; the `a44e8ef` installer adds one
  before the fallback (see the fix round above).
- **History (2026-12-30, earlier builds):** live boots on `3657967` (first-run
  dialog, MiSans, Windows layout, no branding/Kvantum yet, Welcome Center
  covered the dialog), `f3e282a` (branding/Kvantum present, stock KDE flower
  wallpaper, locale warnings) and `86c91e3` (Welcome Center, wallpaper and
  locale fixed on full and lite). The first install run on `86c91e3` printed
  `Halcora is installed on /dev/vda.` but its disk stopped at `grub>` (no
  kernel or initramfs in target `/boot`); `e4c51f7` fixed that, and its full
  ISO installed on BIOS and rebooted, but left
  `systemd-networkd-wait-online.service` failed because removing
  `/etc/machine-id` made systemd re-apply the preset policy and re-enable
  networkd. Commit `7ee0d10` added `systemd-machine-id-setup` and the networkd
  masks; its first UEFI attempt failed at `mkfs.fat: unable to open : No such
  file or directory` because `lsblk` ran before udev showed the new partitions.
  Commit `831c504` added `udevadm settle` and a partition retry loop, after
  which all three installs above passed. Full report and captures:
  `docs/boot-proof/` (the failed UEFI capture is
  `halcora-2026.12.30-proof-uefi-fail-mkfs.png`).

**Built and checked in CI:**

- CI builds all eleven Halcora packages and both live images (`full` and
  `lite`). The images built from `831c504` install all eleven, including
  `halcora-branding` (`/etc/os-release`, wallpapers and the Discover listing)
  and `kvantum` in both tiers. The images from `a44e8ef` add the macOS Plasma 6
  layout, the clock fix, the 120-file Plasma style map, the named UEFI entry
  and the importer entry.
- Both layouts rewrite only the desktop-theme `name=` key under
  `[plasmarc][Theme]` with `scripts/rewrite-lookandfeel-defaults`. A fixture
  test in `Check` proves that decoy `name=` lines in other groups are untouched
  and that a missing or duplicate key fails the rewrite.
- The Windows layout's Fluent JS is rewritten by `scripts/rewrite-layout-wallpaper`
  from upstream's hardcoded `/home/vince/...` wallpaper path to the installed
  Halcora wallpaper; `halcora-layout` also applies that wallpaper with
  `plasma-apply-wallpaperimage` after either layout. `Check` exercises the
  helper against a fixture and a failure case.
- The Windows layout's Fluent theme is rewritten to the Plasma 6 plasmoids
  `org.kde.plasma.digitalclock` and `org.kde.plasma.showdesktop` (upstream's
  Plasma 5 `splitdigitalclock` and `win7showdesktop` do not load on Plasma 6,
  which is why the taskbar clock was empty). `Check` guards the rewrite.
- The macOS layout ships a Plasma 6 layout script (`halcora-macos-layout.js`),
  a `layoutdefaults` file with `ButtonsOnLeft=XIA` and an empty
  `ButtonsOnRight` (Plasma 6.8 reads titlebar buttons from there), every
  WhiteSur-dark aurorae variant, and a `halcora-layout` rewrite that writes
  `ButtonsOnLeft` with `kwriteconfig6` for both layouts. `Check` guards the
  Plasma 6 widget names in both layouts and `ButtonsOnLeft=XIA` in the macOS
  defaults and the switcher.
- KDE Welcome Center is pre-seeded off with `plasma-welcomerc` in the live
  account and `/etc/skel` (`LastSeenVersion=6.8.4`, `ShowUpdatePage=false`,
  `LiveEnvironment=false`); `Check` guards those values and the first-run
  autostart entry. `/etc/locale.conf` is `LANG=C.UTF-8` to match the locale
  available in the image.
- The Kvantum theme ships recoloured light and dark configs and SVGs, plus
  `/etc/xdg/Kvantum/kvantum.kvconfig`, which selects `HalcoraHyperOS`.
- The Plasma style recolour was checked against the pinned Fluent-kde tree and
  by the package build: all 120 `.svgz` files change, none of the mapped Breeze
  literals remain and the accent blue is in 85 files. The build fails if the
  file count, the changed count, a leftover mapped literal or the accent does
  not match. The map works on colour literals; the shapes are still Fluent's.
- `halcora-migrate` is wired to the app menu (`halcora-import.desktop`,
  **Import Files from Windows**), the live polkit rule permits
  `/usr/bin/halcora-migrate`, and the script checks the NTFS dirty flag and
  lists partitions with `lsblk -prno`.
- The **Check** workflow validates package names, shell and PKGBUILD syntax,
  colour schemes, SVG and JSON files, the palette rule (no stray colour
  literals outside the theme and branding packages), the image's package list, the `name=`
  rewrite, Kvantum selection, the Windows layout clock rewrite and the macOS
  layout files.
- `Halcora.exe` compiles, its sizing logic is self-tested in CI on Windows, and
  the fallback `Halcora-VM.ps1` is checked for syntax and its `-ShowCommand`
  output. The 2026-12-30 asset is 65,877,912 bytes, SHA-256
  `a82fd68a65353527762ea49677f24f787bfd54a2f68d54793b0c82956952d8c4`.
- The project site's self-checks run on every page load.

**Never yet done (not "probably fine"):**

- Installing or booting on real hardware, with Secure Boot on or off, or with
  network and sound. The QEMU runs used no NIC and no sound device. The images
  are unsigned, so Secure Boot stays off until a signed build exists; see
  [docs/SECURE-BOOT.md](docs/SECURE-BOOT.md).
- Booting from the named `Halcora` entry itself: the entry was proved with
  `efibootmgr -v` in the live system after install, and the installed disk
  booted with fresh OVMF variables through the removable fallback. A firmware
  that only boots the named entry is untested.
- Installing the lite image on BIOS/syslinux: the lite image booted live on
  BIOS, and was installed on UEFI; a lite install on BIOS is untested.
- The macOS layout on real hardware or on an existing Arch Plasma desktop.
- Loading the Discover featured listing in Discover, and auditing the Halcora
  wallpaper package metadata in the wallpaper picker.
- Running `packages/install-existing-plasma.sh` on an existing Plasma desktop.
- Double-clicking `Halcora.exe` on Windows, or copying from a real NTFS disk
  with `halcora-migrate` (it was started in the live session and reported
  `No NTFS partition found`).
- The live session locks its screen after five minutes idle and the live
  account has no password; the UEFI install proof sent Shift key presses during
  the copy so the installer stayed visible.

**Fixed after the earlier 2026-12-30 boots:** KDE's Welcome Center no longer
opens over Halcora's first-run dialog (pre-seeded `plasma-welcomerc`), the
Windows layout now selects the installed Halcora wallpaper instead of the stock
KDE flower (upstream Fluent's layout named an author's `/home/vince/...` path),
and the locale is `C.UTF-8` so Qt no longer warns. The `86c91e3` full and lite
boots in `docs/boot-proof/` show all three fixed. **Fixed after the first
install run:** `e4c51f7` makes the installer copy the kernel to
`/boot/vmlinuz-linux`, build a real initramfs, fail if `grub.cfg` has no Linux
entry, and copy the live account's `~/.config` so the layout, theme and
first-run marker carry over. **Fixed after the `e4c51f7` install:** `7ee0d10`
adds a fresh machine ID and masks the networkd units in the target; `831c504`
waits for the new partitions after `sfdisk`. Three installs on `831c504` (full
BIOS, full UEFI, lite UEFI) show `0 loaded units listed.` **Fixed in the
`a44e8ef` round:** the macOS layout now applies as a WhiteSur-style Plasma 6
layout with left-side buttons, the Plasma style recolour covers all 120 files,
the taskbar clock shows at 1280x800, the UEFI installer records a named
`Halcora` NVRAM entry before the removable fallback, `halcora-migrate` has an
app-menu entry, and `Halcora.exe` was rebuilt. Still open: the untested paths
above.

**In the image now (built from `a44e8ef`):** Arch Linux and KDE Plasma 6 on
Wayland, SDDM autologin to a `live` account, NetworkManager, the applications
listed above, `kvantum` in both tiers, and all eleven Halcora packages: the
HyperOS colour schemes, window decoration, Kvantum theme, 120-file Plasma style
recolour, both icon themes, cursor theme, both layouts, layout switcher,
first-run dialog, new-account defaults, importer and branding. `halcora-install`
(starter from the **Install Halcora** launcher in a Konsole window) unpacks the
live image to disk. Two UEFI boot entries exist: the default uses nouveau, and
the second adds `module_blacklist=nouveau` for the NVIDIA route. Neither loads
a proprietary driver yet; see [docs/NVIDIA.md](docs/NVIDIA.md). At the first
live login, one dialog asks: **Windows layout or macOS layout?** KDE's Welcome
Center remains installed and launchable by hand, but does not auto-open over
Halcora's dialog.

**Not in the image yet:** proprietary NVIDIA driver (see
[docs/NVIDIA.md](docs/NVIDIA.md)), install-alongside partitioning, printing and
Bluetooth in the lite tier, and any translation.

**Coming next:** test real hardware (UEFI and BIOS, Secure Boot off), network
with a real link, sound, `Halcora.exe` on Windows and `halcora-migrate` on a
real NTFS disk; load the Discover listing; add NVIDIA driver installation;
and research install-alongside. See [docs/ROADMAP.md](docs/ROADMAP.md) and
[docs/TASKS.md](docs/TASKS.md).

## What we author vs. what we borrow

- **Borrowed:** the base system, package manager, Plasma shell, Kvantum (the
  Arch package; its config is recoloured), icons and layouts derived from
  Fluent-kde and WhiteSur-kde (pinned by commit), the live image tooling, the
  app store. Every component and its licence is listed in
  [docs/REUSE.md](docs/REUSE.md).
- **Authored:** the installer, the layout switcher, the HyperOS palette and
  recoloured decoration, Kvantum theme recolour, wallpapers, the first-run
  question, the read-only Windows import tool, and the glue between them.

### Shared tooling (os-kit)

`iso/build.sh` and the ISO workflow use the shared
[os-kit](https://github.com/Ron-warrior/os-kit) tools, pinned to commit
`452a2cd53f703cb81e698cb9960cc47063ae8575` in `scripts/os-kit.sh`:
`bin/iso-check.py` checks each built ISO (volume descriptors, cut-off download,
El Torito boot record), `bin/release-sums.sh` writes and verifies
`SHA256SUMS`, `bin/release-check.sh` checks the release folder before
publishing, and `bin/qemu-boot.py` boots the real live ISO in the CI
`live-proof` job.

The `live-proof` job in `.github/workflows/iso.yml` boots the full and lite
ISOs on BIOS and UEFI/OVMF with `qemu-boot.py --iso`, waits for the
`HALCORA_LIVE_READY` marker written once SDDM and Plasma are running, and
uploads `live.log` and `live-desktop.png`. `docs/TESTING.md` has the exact
QEMU command, and `iso/README.md` describes the job. `bin/qemu-boot.py` from
the same kit also made the historical QEMU boot proofs in `docs/boot-proof/`.

## Reporting issues

- **Booted the ISO?** Use the **Boot or install report** issue template and
  follow [docs/TESTING.md](docs/TESTING.md). A failed boot is as useful as a
  successful one. Reports for real hardware (UEFI or BIOS, Secure Boot off,
  full or lite), network with a real link, sound, `Halcora.exe` on Windows,
  `halcora-migrate` on a real NTFS disk and the packages on an existing Arch
  Plasma desktop are the most useful right now.
- **Tried the packages on Plasma?** Use the **Theme or layout report** template
  and paste the command and the full output.
- **Found a bug or have an idea?** [Open an issue](https://github.com/Ron-warrior/halcora/issues/new/choose).
- **Security issue?** Report it privately as described in [SECURITY.md](SECURITY.md).

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) first. The most useful help is a boot
report, a theme report, or a small pull request that fixes one thing. The
`Check` workflow runs on every pull request; the `ISO` workflow builds both
images.

Good first issues are labelled
[`good first issue`](https://github.com/Ron-warrior/halcora/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22).
If you want the project to keep going, a star helps other people find it.

## Where to read next

**If you are an AI agent picking this up:** start at [AGENTS.md](AGENTS.md), then
[docs/STATE.md](docs/STATE.md) and [docs/TASKS.md](docs/TASKS.md).

- [docs/STATE.md](docs/STATE.md) — verified current state, with dates
- [docs/boot-proof/README.md](docs/boot-proof/README.md) — latest boot report, screenshots and per-image hashes, plus earlier boot notes
- [docs/TESTING.md](docs/TESTING.md) — the human boot and install protocol
- [docs/ROADMAP.md](docs/ROADMAP.md) — phases, ordered ISO-first
- [docs/DESIGN.md](docs/DESIGN.md) — the visual spec and layout component mapping
- [docs/DECISIONS.md](docs/DECISIONS.md) — settled decisions and why
- [docs/LEGAL.md](docs/LEGAL.md) — what we may redistribute
- [docs/BUILDING.md](docs/BUILDING.md) — how the image and packages are built
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — the layers and which upstream owns each
- [docs/NVIDIA.md](docs/NVIDIA.md) — what the image has for NVIDIA today and the planned chwd path for hybrid graphics
- [docs/SECURE-BOOT.md](docs/SECURE-BOOT.md) — the unsigned ISO under Secure Boot, and enrolling your own key
- [iso/README.md](iso/README.md) — how the image is built and what is still missing
- [packages/README.md](packages/README.md) — the package set
- [windows/README.md](windows/README.md) — the Windows VM launcher
- [index.html](index.html) — the project site: a 32-bit Linux console in a tab and the sizing rule used by the Windows app. It is not Halcora in a browser.

## License

Halcora is free software under the GPL-3.0-or-later. See [LICENSE](LICENSE).
