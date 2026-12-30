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

> **Status: prealpha. The live desktop boots; the installer has never run.**
> On 2026-12-30 the current full ISO booted in QEMU/KVM to a KDE Plasma 6
> Wayland desktop. The **Welcome to Halcora** dialog appeared, accepted the
> Windows layout, and the Windows taskbar and launcher were applied. The
> installer was not started, and the macOS layout, UEFI, lite image, network,
> sound and real hardware are untested. The booted image predated the branding,
> Kvantum and theme-rewrite fixes now in this tree, so the rebuilt image has not
> been booted yet. Real captures and the full report are in
> [docs/boot-proof/](docs/boot-proof/README.md).

![Halcora's first-run dialog on the live Plasma desktop, 2026-12-30](docs/boot-proof/halcora-2026.12.30-02-first-run-windows-or-macos.png)

*First real boot, 2026-12-30: the first-run dialog over the stock KDE
wallpaper. The booted image had no Halcora wallpapers yet; the rebuilt image
adds them, but their automatic selection is not verified.*

---

## What Halcora is

Halcora keeps the habits you already have from Windows and skins them with a
HyperOS-style surface:

- **Windows layout by default** — taskbar, Start-style launcher, tray, window
  snapping, double-click, window buttons on the right. It applied in the first
  QEMU boot.
- **macOS layout one command away** — menu bar, dock, window buttons on the
  left, applied with `halcora-layout macos`. Built, not yet booted.
- **One HyperOS surface over both** — light and dark colour schemes, an Aurorae
  window decoration, a Kvantum theme with the light and dark configs recoloured,
  a partial Plasma style recolour, icons, cursors, and one accent blue.
- **One question at first login** — Windows or macOS? That is the whole wizard.
  It showed on the first boot.
- **A read-only Windows file importer** — `halcora-migrate` copies Documents,
  Desktop, Downloads, Pictures, Music and Videos from a Windows profile and
  never writes to the Windows disk. Command line only; never run yet.
- **Halcora identity** — `/etc/os-release`, two vector wallpapers and a Discover
  featured listing, installed by `halcora-branding` in the rebuilt image.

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
| `halcora-full-2026.12.30-x86_64.iso` | A desktop: 8 GB RAM or more, 4 cores, discrete or recent integrated GPU | 1.85 GiB (1.99 GB) |
| `halcora-lite-2026.12.30-x86_64.iso` | A budget laptop: 4 GB RAM, 2 cores, integrated graphics | 1.44 GiB (1.55 GB) |

The `prealpha` tag is a moving pre-release: each build replaces the images
under the same tag. The 2026.12.30 image booted on 2026-12-30 was built before
`halcora-branding` and Kvantum were added to the image; the next build from
this commit adds them, so the file sizes can change. Check the release body for
the commit it was built from and use the newest date.

The full image carries Plasma, KDE applications (Dolphin, Kate, Ark, Gwenview,
Okular, KCalc, Konsole), Discover with Flatpak, Firefox, printing and Bluetooth.
The lite image carries the same Plasma desktop, theme, layouts and installer,
without Discover, Flatpak, Firefox, printing, Bluetooth or the extra KDE apps
(Dolphin, Kate, Ark and Konsole remain). Both tiers include Kvantum.

Verify the download against `SHA256SUMS` on the release page before writing it
to a USB stick (Rufus in **DD mode**).

**Never install this on a machine you care about.** The installer erases the
whole disk you name, after you type its name to confirm. It is erase-disk only
and has never been started.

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
build, and the first QEMU boot applied the Windows layout, but these packages
have not been tried on a real Plasma desktop. The Kvantum theme, the Plasma
style recolour and the macOS layout have not been seen on a desktop yet. If
something fails, the error says where; an issue with that message is a real
contribution.

## What works today, and what is coming

**Observed on the first boot (2026-12-30, QEMU/KVM, full ISO):**

- The SeaBIOS syslinux menu appeared and auto-booted the default entry.
- The live KDE Plasma 6 Wayland desktop appeared in about 85 seconds.
- SDDM autologged in the `live` account.
- Halcora's first-run dialog asked **Windows or macOS?** and the Windows choice
  applied the Windows-style taskbar and launcher. The MiSans Yes/No dialog also
  appeared.
- Not tested in that boot: the installer, installed-system reboot, UEFI, lite
  image, macOS layout, network, sound and real hardware.

**Built and checked in CI:**

- CI builds all eleven Halcora packages and both live images (`full` and
  `lite`). The image built from this commit installs all eleven, including
  `halcora-branding` (`/etc/os-release`, wallpapers and the Discover listing)
  and `kvantum` in both tiers.
- Both layouts rewrite only the desktop-theme `name=` key under
  `[plasmarc][Theme]` with `scripts/rewrite-lookandfeel-defaults`. A fixture
  test in `Check` proves that decoy `name=` lines in other groups are untouched
  and that a missing or duplicate key fails the rewrite.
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

- Re-booting the rebuilt image with branding, Kvantum and the new theme
  rewrites; seeing the Halcora wallpapers, the Kvantum widgets, the Plasma style
  recolour or the macOS layout on a screen.
- Starting or completing an install with `halcora-install`, or rebooting an
  installed system.
- Booting UEFI, the lite image, or real hardware; testing network and sound.
- Loading the Discover featured listing in Discover.
- Running `packages/install-existing-plasma.sh` on an existing Plasma desktop.
- Double-clicking `Halcora.exe` on Windows or running `halcora-migrate` on NTFS.

**Known issues from the first boot:**

- KDE's Welcome Center opens in front of Halcora's first-run dialog. A new user
  sees KDE's welcome first and must close it to see Halcora's question.
- The desktop background after applying the Windows layout was plain white.
  The booted image had no branding wallpapers; the rebuilt image adds them, but
  automatic wallpaper selection after a layout switch is not verified.

**In the image now (rebuilt from this commit):** Arch Linux and KDE Plasma 6 on
Wayland, SDDM autologin to a `live` account, NetworkManager, the applications
listed above, `kvantum` in both tiers, and all eleven Halcora packages: the
HyperOS colour schemes, window decoration, Kvantum theme, partial Plasma style
recolour, both icon themes, cursor theme, both layouts, layout switcher,
first-run dialog, new-account defaults, importer and branding. `halcora-install`
(starter from the **Install Halcora** launcher in a Konsole window) unpacks the
live image to disk. Two UEFI boot entries exist: the default uses nouveau, and
the second adds `module_blacklist=nouveau` for the NVIDIA route. At the first
live login, one dialog asks: **Windows layout or macOS layout?**

**Not in the image yet:** proprietary NVIDIA driver, install-alongside
partitioning, printing and Bluetooth in the lite tier, and any translation.

**Coming next:** re-boot the rebuilt image, test the installer on a sacrificial
disk, check the macOS layout and UEFI, hide KDE's Welcome Center, finish the
Plasma style recolour, and add NVIDIA driver installation. See
[docs/ROADMAP.md](docs/ROADMAP.md) and [docs/TASKS.md](docs/TASKS.md).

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
  successful one. Reports for the rebuilt image, UEFI, the lite image, the macOS
  layout and real hardware are the most useful right now.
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
- [docs/boot-proof/README.md](docs/boot-proof/README.md) — first real boot report and screenshots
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
