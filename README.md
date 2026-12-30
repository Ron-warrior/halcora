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

> **Status: prealpha. Both live desktops boot; the 2026.12.30 full image installs and reboots.**
> On 2026-12-30 the full and lite ISOs built from `86c91e3` booted in QEMU/KVM
> to a KDE Plasma 6 Wayland desktop. The same day the full ISO rebuilt from
> `e4c51f7` was installed from its live desktop to a blank disk and rebooted
> into the installed Plasma desktop with the Windows layout, the Halcora
> wallpaper, Kvantum widgets and HyperOS-light colours kept. The first install
> run, on the `86c91e3` image, completed but left a disk that stopped at `grub>`;
> `e4c51f7` fixed the installer. One installed systemd unit still fails
> (`systemd-networkd-wait-online.service`), and the macOS layout, UEFI, network,
> sound and real hardware are untested. Real captures and the full report are in
> [docs/boot-proof/](docs/boot-proof/README.md).

![Installed Halcora desktop after the Windows layout was kept, 2026-12-30](docs/boot-proof/halcora-2026.12.30-install-14-installed-desktop.png)

*Installed 2026.12.30 full image from `e4c51f7`, right after logging in to the
installed system: the Windows-style taskbar and Halcora wallpaper chosen in the
live session are already in place, with no first-run dialog. The live first-run,
installer and installed-system captures are in `docs/boot-proof/`.*

---

## What Halcora is

Halcora keeps the habits you already have from Windows and skins them with a
HyperOS-style surface:

- **Windows layout by default** — taskbar, Start-style launcher, tray, window
  snapping, double-click, window buttons on the right. It applied in the
  2026-12-30 QEMU boots of both tiers.
- **macOS layout one command away** — menu bar, dock, window buttons on the
  left, applied with `halcora-layout macos`. Built, not yet applied on a
  desktop.
- **One HyperOS surface over both** — light and dark colour schemes, an Aurorae
  window decoration, a Kvantum theme with the light and dark configs recoloured,
  a partial Plasma style recolour, icons, cursors, and one accent blue. The
  HyperOS-light shell and Kvantum style were seen on the Windows layout in the
  2026-12-30 QEMU boots.
- **One question at first login** — Windows or macOS? That is the whole wizard.
  It showed directly on first login in the 2026-12-30 boots of both tiers.
- **A read-only Windows file importer** — `halcora-migrate` copies Documents,
  Desktop, Downloads, Pictures, Music and Videos from a Windows profile and
  never writes to the Windows disk. Command line only; never run yet.
- **Halcora identity** — `/etc/os-release`, two vector wallpapers and a Discover
  featured listing, installed by `halcora-branding`. `/etc/os-release` and the
  Halcora wallpaper were verified in the 2026-12-30 boots.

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
under the same tag. The current 2026.12.30 pair was built from `e4c51f7`: the
full image booted, installed to a blank disk and rebooted in QEMU/KVM on
2026-12-30, and the lite image from `e4c51f7` has not been booted yet (the
lite boot was from `86c91e3`). `docs/boot-proof/` names the exact asset names,
sizes and SHA-256 hashes. Check the release body for the commit it was built
from and use the newest date.

The full image carries Plasma, KDE applications (Dolphin, Kate, Ark, Gwenview,
Okular, KCalc, Konsole), Discover with Flatpak, Firefox, printing and Bluetooth.
The lite image carries the same Plasma desktop, theme, layouts and installer,
without Discover, Flatpak, Firefox, printing, Bluetooth or the extra KDE apps
(Dolphin, Kate, Ark and Konsole remain). Both tiers include Kvantum.

Verify the download against `SHA256SUMS` on the release page before writing it
to a USB stick (Rufus in **DD mode**).

**Never install this on a machine you care about.** The installer erases the
whole disk you name, after you type its name to confirm. It is erase-disk only,
with no install-alongside path. One QEMU install is recorded in
`docs/boot-proof/`; there is no hardware install yet.

### Run it on Windows

`Halcora.exe` from the same release runs the image in a QEMU window without
changing your Windows installation; it downloads the image on first run. See
[windows/README.md](windows/README.md). It has never been double-clicked; the
first report is welcome.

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
build, and the 2026-12-30 QEMU live boots of both tiers and the installed full
system confirmed the Windows layout, the Halcora wallpaper,
`widgetStyle=kvantum` and the HalcoraHyperOS colour scheme and Plasma style on
that layout. The packages have not been tried on a
real Plasma desktop, the macOS layout is unseen, and the Plasma style recolour
is still partial. Also, `install-existing-plasma.sh` does not install
`halcora-branding`, so `/usr/share/wallpapers/Halcora/...` is absent there and
`halcora-layout` leaves the current wallpaper alone instead of failing. If
something fails, the error says where; an issue with that message is a real
contribution.

## What works today, and what is coming

**Observed on 2026-12-30 (QEMU/KVM, BIOS/syslinux):**

- **Live (`86c91e3`, full and lite):** the SeaBIOS syslinux menu appeared and
  auto-booted the default entry. The live KDE Plasma 6 Wayland desktop appeared
  in about 100 s (full) and 105 s (lite); SDDM autologged in the `live`
  account. On first login Halcora's first-run dialog asked **Windows or macOS?**
  directly, with **no KDE Welcome Center** over it. Choosing Windows and saying
  No to the MiSans dialog applied the Windows-style taskbar, the Halcora
  wallpaper (`halcora-light.svg`) and the HyperOS-light shell, on both tiers.
  `/etc/os-release` reported `NAME="Halcora"`, `ID=halcora`,
  `IMAGE_ID=halcora-full` and `IMAGE_VERSION=2026.12.30`; `kreadconfig6`
  reported `widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight` and Plasma
  theme `HalcoraHyperOS`; the locale was `C.UTF-8` with no Qt locale warning.
- **Install and installed boot (`e4c51f7`, full):** with a blank 20 GiB virtio
  disk attached, **Install Halcora** on the live desktop asked for a disk
  (`vda`, typed twice), a name (`Halcora Tester`), a username (`tester`) and a
  password (twice). It partitioned and formatted the disk, unpacked the live
  system, built the initramfs, installed GRUB for BIOS and printed
  `Halcora is installed on /dev/vda.` The disk then booted alone through GRUB
  (`Booting 'Halcora Linux'`) and SDDM to the installed Plasma 6 Wayland
  desktop. The installed desktop kept the Windows layout, Halcora wallpaper,
  `widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight`, Plasma style
  `HalcoraHyperOS` and the `first-run-done` marker from the live session, with
  no first-run dialog. `/boot` holds `vmlinuz-linux` and `initramfs-linux.img`;
  root's shell is `/usr/bin/bash`; `tester` is in wheel, video, audio, storage
  and network; `sudo` works; the `live` account, live sysusers file, polkit rule
  and SDDM autologin are gone; `pacman-init.service` is absent; `iwd.service`
  is disabled; SDDM is enabled; the locale is `C.UTF-8`.
- **Still broken on the installed system:**
  `systemd-networkd-wait-online.service` is `loaded failed failed` with
  `Timeout occurred while waiting for network connectivity.` and
  `Failed to start Wait for Network to be Online.` Systemd's first-boot preset
  re-enables networkd because the installer removes `/etc/machine-id`, and the
  test VM has no NIC. The desktop is not affected; the fix needs a new ISO.
- **First install run (`86c91e3`, full) failed at boot:** the installer printed
  `Halcora is installed on /dev/vda.` but `/boot` on the target held only
  `grub/`, no kernel or initramfs, and `grub.cfg` had no Linux entry; the disk
  stopped at `grub>`. Fixed by `e4c51f7`. The earlier pre-branding boot
  (`3657967`) and intermediate boot (`f3e282a`) reports also remain in
  `docs/boot-proof/` as history.

**Built and checked in CI:**

- CI builds all eleven Halcora packages and both live images (`full` and
  `lite`). The image built from `e4c51f7` installs all eleven, including
  `halcora-branding` (`/etc/os-release`, wallpapers and the Discover listing)
  and `kvantum` in both tiers.
- Both layouts rewrite only the desktop-theme `name=` key under
  `[plasmarc][Theme]` with `scripts/rewrite-lookandfeel-defaults`. A fixture
  test in `Check` proves that decoy `name=` lines in other groups are untouched
  and that a missing or duplicate key fails the rewrite.
- The Windows layout's Fluent JS is rewritten by `scripts/rewrite-layout-wallpaper`
  from upstream's hardcoded `/home/vince/...` wallpaper path to the installed
  Halcora wallpaper; `halcora-layout` also applies that wallpaper with
  `plasma-apply-wallpaperimage` after either layout. `Check` exercises the
  helper against a fixture and a failure case.
- KDE Welcome Center is pre-seeded off with `plasma-welcomerc` in the live
  account and `/etc/skel` (`LastSeenVersion=6.8.4`, `ShowUpdatePage=false`,
  `LiveEnvironment=false`); `Check` guards those values and the first-run
  autostart entry. `/etc/locale.conf` is `LANG=C.UTF-8` to match the locale
  available in the image.
- The Kvantum theme ships recoloured light and dark configs and SVGs, plus
  `/etc/xdg/Kvantum/kvantum.kvconfig`, which selects `HalcoraHyperOS`.
- The Plasma style recolour was checked against the pinned Fluent-kde tree, not
  a CI build log: 79 of 120 `.svgz` files match the map and the accent changes
  in 69 files. It is a **partial** recolour: 41 files are untouched and Breeze
  base colours remain. The build fails if the accent matches zero files.
- The **Check** workflow validates package names, shell and PKGBUILD syntax,
  colour schemes, SVG and JSON files, the palette rule, the image's package
  list, the `name=` rewrite and Kvantum selection.
- `Halcora.exe` compiles and its sizing logic is self-tested in CI on Windows.
- The project site's self-checks run on every page load.

**Never yet done (not "probably fine"):**

- Fixing the failed `systemd-networkd-wait-online.service` unit on the
  installed system, and installing a second time from an ISO that includes the
  fix.
- Installing or booting on UEFI, or testing network, sound and real hardware.
- Applying the macOS layout on a desktop.
- Loading the Discover featured listing in Discover, and auditing the Halcora
  wallpaper package metadata in the wallpaper picker.
- Running `packages/install-existing-plasma.sh` on an existing Plasma desktop.
- Double-clicking `Halcora.exe` on Windows or running `halcora-migrate` on NTFS.

**Fixed after the earlier 2026-12-30 boots:** KDE's Welcome Center no longer
opens over Halcora's first-run dialog (pre-seeded `plasma-welcomerc`), the
Windows layout now selects the installed Halcora wallpaper instead of the stock
KDE flower (upstream Fluent's layout named an author's `/home/vince/...` path),
and the locale is `C.UTF-8` so Qt no longer warns. The `86c91e3` full and lite
boots in `docs/boot-proof/` show all three fixed. **Fixed after the first
install run:** `e4c51f7` makes the installer copy the kernel to
`/boot/vmlinuz-linux`, build a real initramfs, fail if `grub.cfg` has no Linux
entry, and copy the live account's `~/.config` so the layout, theme and
first-run marker carry over. Still open: the failed networkd wait-online unit,
the macOS layout, and the partial Plasma style recolour.

**In the image now (built from `e4c51f7`):** Arch Linux and KDE Plasma 6 on
Wayland, SDDM autologin to a `live` account, NetworkManager, the applications
listed above, `kvantum` in both tiers, and all eleven Halcora packages: the
HyperOS colour schemes, window decoration, Kvantum theme, partial Plasma style
recolour, both icon themes, cursor theme, both layouts, layout switcher,
first-run dialog, new-account defaults, importer and branding. `halcora-install`
(starter from the **Install Halcora** launcher in a Konsole window) unpacks the
live image to disk. Two UEFI boot entries exist: the default uses nouveau, and
the second adds `module_blacklist=nouveau` for the NVIDIA route. At the first
live login, one dialog asks: **Windows layout or macOS layout?** KDE's Welcome
Center remains installed and launchable by hand, but does not auto-open over
Halcora's dialog.

**Not in the image yet:** proprietary NVIDIA driver, install-alongside
partitioning, printing and Bluetooth in the lite tier, and any translation.

**Coming next:** fix the first-boot networkd preset failure, test UEFI, the
macOS layout and real hardware, finish the Plasma style recolour, load the
Discover listing, and add NVIDIA driver installation. See
[docs/ROADMAP.md](docs/ROADMAP.md) and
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

## Reporting issues

- **Booted the ISO?** Use the **Boot or install report** issue template and
  follow [docs/TESTING.md](docs/TESTING.md). A failed boot is as useful as a
  successful one. Reports for UEFI, the macOS layout, network, sound and real
  hardware (full or lite) are the most useful right now.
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
- [iso/README.md](iso/README.md) — how the image is built and what is still missing
- [packages/README.md](packages/README.md) — the package set
- [windows/README.md](windows/README.md) — the Windows VM launcher
- [index.html](index.html) — the project site: a 32-bit Linux console in a tab and the sizing rule used by the Windows app. It is not Halcora in a browser.

## License

Halcora is free software under the GPL-3.0-or-later. See [LICENSE](LICENSE).
