# Halcora

[![Check](https://github.com/Ron-warrior/halcora/actions/workflows/check.yml/badge.svg)](https://github.com/Ron-warrior/halcora/actions/workflows/check.yml)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue)](LICENSE)

A Linux desktop that **looks like Xiaomi HyperOS**, ships a **Windows-style
layout by default**, and offers a **macOS-style layout as an option**. Built on
Arch Linux and KDE Plasma 6, for people arriving from Windows.

**[Download the prealpha ISO](https://github.com/Ron-warrior/halcora/releases/tag/prealpha)**
· **[Try the look on your Arch desktop](#already-on-kde-plasma)**

> **Status: prealpha, never booted yet.** The live ISO builds in CI and is
> downloadable. The installer has never completed an install. We say so plainly
> on purpose: see [docs/STATE.md](docs/STATE.md). The first person to boot it and
> send a report moves the project a long way, see
> [docs/TESTING.md](docs/TESTING.md).

---

## Why another desktop?

Because switching from Windows should not feel like a punishment. Halcora keeps
the habits you already have and skins them well:

- **Windows layout by default** — taskbar, Start-style launcher, tray, window
  snapping, double-click, buttons on the right.
- **macOS layout one command away** — menu bar, dock, buttons on the left.
- **HyperOS owns the skin in both** — one palette, rounded corners, blur, one
  accent blue. One skeleton at a time, one surface language on top.
- **One question at first login** — Windows or macOS? That is the whole wizard.
- **A read-only Windows file importer** — copies your Documents, Desktop,
  Downloads, Pictures, Music and Videos, and never writes to your Windows disk.

It is not a new kernel, compositor or package manager. It packages what Plasma
already does well instead of rebuilding it.

## Already on KDE Plasma?

You do not need the ISO to see the Halcora look. On Arch Linux with KDE Plasma 6
running, as your normal user:

    sudo pacman -S --needed base-devel git
    git clone https://github.com/Ron-warrior/halcora
    cd halcora
    bash packages/install-existing-plasma.sh win     # or: macos

That builds and installs the seven desktop packages (both layouts, both icon
themes, the cursors, the HyperOS palette and decoration, and the `halcora-layout`
switcher). Switch back at any time with `halcora-layout win` or
`halcora-layout macos`. To undo: `sudo pacman -Rns halcora-layout` and pick your
old Global Theme again.

**Honest limit:** these packages are built by CI from this repository on every
push, and have not been tested on a real desktop yet. If something fails, the
error says where; an issue with that message is a real contribution.

## Download

Two images are published as a moving `prealpha` pre-release:

| Image | For | Size |
|---|---|---|
| `halcora-full-*.iso` | A desktop: 8 GB RAM or more, discrete or recent integrated GPU | about 2 GB |
| `halcora-lite-*.iso` | A budget laptop: 4 GB RAM, two cores, integrated graphics | about 1.5 GB |

Both carry the same Plasma shell, theme, layouts and installer; lite leaves out
the KDE application suite, a browser, Flatpak and printing. Verify the download
against `SHA256SUMS` on the release page before writing it to a USB stick
(Rufus in **DD mode**).

On Windows, `Halcora.exe` from the same release runs the image in a window
without touching your disk. See [windows/README.md](windows/README.md). It has
also never been run; the first double-click report is welcome.

## What is in the image

- Arch Linux + KDE Plasma 6 on Wayland, SDDM autologin to a `live` account.
- NetworkManager, Dolphin, Firefox and the full KDE application set (full tier).
- The Halcora HyperOS palette, icons, cursor theme, window decoration and both
  layouts, built from this repository during the ISO workflow.
- At the first live login, one dialog asks: **Windows layout or macOS layout?**
- `halcora-install`, our own shell-script installer, unpacking the live image to
  disk. Erase-disk only, and **never completed an install**.
- Two UEFI boot entries: the default uses nouveau, the second marks the NVIDIA
  route for when the proprietary driver is set up at install time.

**Not in the image yet:** proprietary NVIDIA driver, install-alongside
partitioning, printing and Bluetooth in the lite tier, any translation.

## What we author vs. what we borrow

- **Borrowed:** the base system, package manager, Plasma shell, icons and
  layouts derived from Fluent-kde and WhiteSur-kde (pinned by commit), the live
  image tooling, the app store. Every component and its licence is listed in
  [docs/REUSE.md](docs/REUSE.md).
- **Authored:** the installer, the HyperOS palette and recoloured decoration,
  wallpapers, the first-run question, the read-only Windows import tool, the
  layout switcher and the glue between them.

## Help wanted

Every open task is real work, and the most valuable ones need a person at a
keyboard with a VM or spare machine:

- **Boot the ISO** in QEMU, VirtualBox or on spare hardware and fill in the
  report in [docs/TESTING.md](docs/TESTING.md). Even "it failed at this line"
  is a result.
- **Try the packages on your Arch desktop** and post a screenshot or an error.
- **Pick a [good first issue](https://github.com/Ron-warrior/halcora/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22).**
- Read [CONTRIBUTING.md](CONTRIBUTING.md) first. Small commits, no build
  claims without a run.

If you want the project to keep going, a star helps other people find it.

## Where to read next

**If you are an AI agent picking this up:** start at `AGENTS.md`, then
`docs/STATE.md` and `docs/TASKS.md`.

- `docs/STATE.md` — verified current state, with dates
- `docs/TESTING.md` — the human boot and install protocol
- `docs/ROADMAP.md` — phases, ordered ISO-first
- `docs/DESIGN.md` — the visual spec and layout component mapping
- `docs/DECISIONS.md` — settled decisions and why
- `docs/LEGAL.md` — what we may redistribute
- `docs/BUILDING.md` — how the image and packages are built
- `docs/ARCHITECTURE.md` — the layers and which upstream owns each
- `iso/README.md` — how the image is built and what is still missing
- `windows/README.md` — the Windows VM launcher
- `index.html` — a browser preview: a 32-bit Linux console in a tab, and the
  sizing rule used by the Windows app. It is not Halcora in a browser.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
