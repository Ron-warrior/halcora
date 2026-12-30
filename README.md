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

> **Status: prealpha. Never booted yet.** CI builds both live images and
> publishes them under the `prealpha` release. Nobody has booted an image on
> real hardware or in a VM yet, and the installer has never completed an
> install. There are no screenshots for the same reason: we have nothing real to
> show. The first boot report moves the project a long way — see
> [docs/TESTING.md](docs/TESTING.md) and [docs/STATE.md](docs/STATE.md).

---

## What Halcora is

Halcora keeps the habits you already have from Windows and skins them with a
HyperOS-style surface:

- **Windows layout by default** — taskbar, Start-style launcher, tray, window
  snapping, double-click, window buttons on the right.
- **macOS layout one command away** — menu bar, dock, window buttons on the
  left, applied with `halcora-layout macos`.
- **One HyperOS surface over both** — light and dark colour schemes, an Aurorae
  window decoration, a Kvantum config, a Plasma style recolour, icons, cursors,
  and one accent blue.
- **One question at first login** — Windows or macOS? That is the whole wizard.
- **A read-only Windows file importer** — `halcora-migrate` copies Documents,
  Desktop, Downloads, Pictures, Music and Videos from a Windows profile and
  never writes to the Windows disk. Command line only; never run yet.

It is not a new kernel, compositor or package manager. It packages what Plasma
already does well instead of rebuilding it.

It is aimed at one person: a Windows user who can install software and manage
files, has never opened a terminal, and does not want to learn an operating
system. [docs/VISION.md](docs/VISION.md) has the full picture.

## Try it

### Download the prealpha ISO

The [`prealpha` release](https://github.com/Ron-warrior/halcora/releases/tag/prealpha)
carries two images, `Halcora.exe` for Windows, and `SHA256SUMS`:

| Image | For | Size (2026.12.27 build) |
|---|---|---|
| `halcora-full-2026.12.27-x86_64.iso` | A desktop: 8 GB RAM or more, 4 cores, discrete or recent integrated GPU | 1.85 GiB (1.99 GB) |
| `halcora-lite-2026.12.27-x86_64.iso` | A budget laptop: 4 GB RAM, 2 cores, integrated graphics | 1.44 GiB (1.55 GB) |

The `prealpha` tag is a moving pre-release: each build replaces the images
under the same tag. Older dated images from earlier builds may still be listed
on the release page — use the newest date.

The full image carries Plasma, KDE applications (Dolphin, Kate, Ark, Gwenview,
Okular, KCalc, Konsole), Discover with Flatpak, Firefox, printing and Bluetooth.
The lite image carries the same Plasma desktop, theme, layouts and installer,
without Discover, Flatpak, Firefox, printing, Bluetooth or the extra KDE apps
(Dolphin, Kate, Ark and Konsole remain).

Verify the download against `SHA256SUMS` on the release page before writing it
to a USB stick (Rufus in **DD mode**).

**Never install this on a machine you care about.** The installer erases the
whole disk you name, after you type its name to confirm. It is erase-disk only.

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
switcher). Switch layouts with `halcora-layout win` or `halcora-layout macos`;
list installed Global Themes with `halcora-layout --list`. To remove them:

    sudo pacman -Rns halcora-layout halcora-lookandfeel-win halcora-lookandfeel-macos \
      halcora-icons-fluent halcora-icons-whitesur halcora-cursors-whitesur \
      halcora-theme-hyperos

Then pick your old Global Theme again.

**Honest limit:** CI builds these packages from this repository on every ISO
build, but they have not been tested on a real desktop yet. If something fails,
the error says where; an issue with that message is a real contribution.

## What works today, and what is coming

**Works today:**

- CI builds all eleven Halcora packages and both live images (`full` and
  `lite`), and publishes them to the `prealpha` release.
- The `Check` workflow validates package names, shell and PKGBUILD syntax,
  colour schemes, SVG and JSON files, the palette rule and the image's package
  list on pushes to `iso/`, `scripts/`, `packages/`, `store/` and the workflows.
- The HyperOS colour schemes, window decoration, Kvantum config and Plasma
  style recolour, both icon themes, the cursor theme, the two layouts, the
  layout switcher, the first-run question, the read-only Windows importer, and
  the placeholder wallpapers and branding are written and packaged.
- `Halcora.exe` compiles and its sizing logic is self-tested in CI on Windows.
- The project site's self-checks run on every page load.

**Never yet done (not "probably fine"):**

- Booting any ISO, on hardware or in a VM.
- Completing an install with `halcora-install`.
- Running the theme packages on a real Plasma desktop.
- Double-clicking `Halcora.exe` on Windows.

**In the image now:** Arch Linux and KDE Plasma 6 on Wayland, SDDM autologin to
a `live` account, NetworkManager, the applications listed above, and ten Halcora
packages built from this repository during the ISO workflow: the HyperOS colour
schemes, window decoration, Kvantum config and Plasma style recolour (installed
only if the recolour matched; the Kvantum application itself is not in either
image), both icon themes, the cursor theme, both layouts,
the layout switcher, the first-run dialog, the new-account defaults and the
importer. At the first live login, one dialog asks: **Windows layout or macOS
layout?** `halcora-install` (started from the **Install Halcora** launcher in a
Konsole window) unpacks the live image to disk. Two UEFI boot entries exist: the
default uses nouveau, and the second adds `module_blacklist=nouveau` for the
NVIDIA route. The packages are built in CI but have never been booted, so the
desktop look is untested, like everything else here.

**Not in the image yet:** proprietary NVIDIA driver, install-alongside
partitioning, printing and Bluetooth in the lite tier, any translation, and
`halcora-branding` (wallpapers, `/etc/os-release` override and placeholder
branding files). Branding is deliberately left out until after the first boot
test.

**Coming next:** the first boot report, the first completed install, a verified
Plasma style recolour, NVIDIA driver installation. See
[docs/ROADMAP.md](docs/ROADMAP.md) and [docs/TASKS.md](docs/TASKS.md).

## What we author vs. what we borrow

- **Borrowed:** the base system, package manager, Plasma shell, icons and
  layouts derived from Fluent-kde and WhiteSur-kde (pinned by commit), the live
  image tooling, the app store. Every component and its licence is listed in
  [docs/REUSE.md](docs/REUSE.md).
- **Authored:** the installer, the layout switcher, the HyperOS palette and
  recoloured decoration, wallpapers, the first-run question, the read-only
  Windows import tool, and the glue between them.

## Reporting issues

- **Booted the ISO?** Use the **Boot or install report** issue template and
  follow [docs/TESTING.md](docs/TESTING.md). A failed boot is as useful as a
  successful one.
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
