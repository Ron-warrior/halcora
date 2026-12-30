# Building it

The shortest path from this repository to a desktop you can look at. Every step
below runs on a machine; CI runs the package and image builds. The images built
from `831c504` were installed to blank disks and rebooted in QEMU/KVM: the full
ISO on BIOS and UEFI/OVMF, the lite ISO on UEFI/OVMF, all with `systemctl
--failed` → `0 loaded units listed.` The 2026-12-30 fix round (build from
`a44e8ef`) booted live in QEMU/KVM on BIOS (full and lite) and UEFI/OVMF
(full), applied both layouts, showed the full Plasma style recolour and the
clock at 1280x800, installed the full ISO with a named `Halcora` UEFI NVRAM
entry and booted the installed disk (`docs/boot-proof/README.md`). Hardware
install/boot, Secure Boot, network and sound are untested.

Read `docs/STATE.md` first if you want to know what is verified. This page is
purely mechanical.

---

## 1. Build the packages

Needs Arch, a normal user account (not root), and network for the source
checkouts.

    sudo pacman -S --needed base-devel
    ./packages/build.sh

It runs `makepkg` per directory and then `repo-add`, leaving a pacman repository
in `packages/repo`. CI runs this same script (with `NODEPS=1`) as part of every
ISO build; all eleven packages built in the 2026-12-30 ISO run on `831c504`. A
local run is the first step towards trying them on your own Plasma desktop.

If one fails, its message names a file and a line; fix that one and run it
again. Do not add a package or relax a check to make a failure go away. The most
likely failures, in order:

- a `source` alias that does not match the directory the build `cd`s into — the
  alias must be spelled exactly like the upstream repository;
- a tool a recipe declares in `makedepends` that the machine lacks;
- the Plasma style recolour reporting that it matched nothing (a warning, not a
  failure: the palette, decoration and Kvantum theme still install). If no file
  contains the accent literal, the build fails instead of shipping an unaccented
  style.

## 2. Build the image with those packages in it

    sudo HALCORA_REPO=$PWD/packages/repo bash ./iso/build.sh
    sudo TIER=lite HALCORA_REPO=$PWD/packages/repo bash ./iso/build.sh

That adds a `[halcora]` stanza to the profile's `pacman.conf` and all eleven
Halcora packages, including `halcora-branding`, to its package list. CI always
sets `HALCORA_REPO`; without it the image builds with stock Plasma and no
Halcora packages at all. The output is `out/halcora-*.iso`. GitHub caps a
release asset at 2 GiB. The booted and installed `831c504` full image is 1.86 GiB
(1,992,196,096 bytes), about 148 MiB of headroom; the lite image is 1,444 MiB.
Check the full ISO's size before adding packages.

## 3. Boot it

`docs/TESTING.md` is the protocol, including what to do when it does not boot and
the four ways that can look. `docs/boot-proof/README.md` has a complete headless
QEMU/KVM recipe and the latest install and boot report (2026-12-30: full ISO
from `831c504` installed to a blank 20 GiB disk and rebooted on BIOS and
UEFI/OVMF, lite ISO installed and rebooted on UEFI/OVMF; each installed desktop
kept the Windows layout, wallpaper, Kvantum and HyperOS-light colours, and each
printed `systemctl --failed` → `0 loaded units listed.`). Earlier live boots and
the failed UEFI capture are in the same report.

Boot the USB stick. On UEFI there are two entries: the default one, and one
marked **(NVIDIA)** which blacklists nouveau. Neither loads a proprietary driver
yet, so the default is the one to use.

At the first live login a dialog asks one question: Windows layout or macOS
layout. That is the whole of the design showing up at once. In the 2026-12-30
full and lite boots from `86c91e3`, KDE's Welcome Center did not open over that
dialog. On the installed systems from `831c504`, the live account's config was copied,
so the first-run dialog did not appear again and the chosen layout was kept.

## 4. Send back the report

`docs/TESTING.md` has the template. The `journalctl -b -p err` line is worth more
than the rest of it put together.

---

## If you only want to look at the theme

You do not need the ISO for that. On any Arch + KDE Plasma 6 machine, as your
normal user:

    sudo pacman -S --needed base-devel git
    git clone https://github.com/Ron-warrior/halcora
    cd halcora
    bash packages/install-existing-plasma.sh win     # or: macos

That builds and installs the seven desktop packages (both layouts, both icon
themes, the cursors, the theme and the switcher), without branding, defaults,
first-run or migrate, and optionally applies a layout. To undo, remove those
seven packages and pick your old Global Theme again. This is the fastest way to
check whether the theme looks right; a Theme or layout issue with a screenshot
or the error text is a real contribution.
