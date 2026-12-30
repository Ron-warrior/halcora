# Roadmap

The order changed once it was decided that a bootable ISO comes first. That is
the right sequencing for a project whose risk lives in the installer and the
image, not in the design: a shell that looks perfect inside a machine you cannot
install is a demo, and an installer that works is a distribution.

## Phase 0 — The image boots

`iso/build.sh` builds, `mkarchiso` succeeds, CI uploads an ISO, the ISO reaches
a Plasma live session on real hardware and in QEMU.

**Exit criterion:** the ISO boots to a desktop on the 10700F / RTX 2060 machine
from USB, on both the UEFI and BIOS paths, with working network and sound.

**Progress:** on 2026-12-30 the full and lite 2026.12.30 images were booted live
in QEMU/KVM on **BIOS** (syslinux) and on **UEFI/OVMF** (systemd-boot menu with
the NVIDIA entry) to the live Plasma 6 Wayland desktop in about 100–130 seconds.
SDDM autologin, the `live` account, the first-run question with no Welcome
Center over it, and the Windows layout with the Halcora wallpaper were
observed. The fix round (build `a44e8ef`) booted live on BIOS (full and lite)
and UEFI/OVMF (full), applied the macOS layout, showed the 120-file Plasma style
recolour at 1280x800 and 1920x1080 and the clock at 1280x800; see
`docs/boot-proof/README.md`. The exit criterion is not met: real hardware,
network with a real link, sound and Secure Boot are still untested.

**Remaining risks:** network behavior with a real link, sound, firmware that
only boots a named UEFI NVRAM boot entry (the entry is now created; booting
through it on firmware is untested), and real hardware.

## Phase 1 — The installer works

`halcora-install` (ADR-17), offline, unpacking the live image from the squashfs.
Erase-disk only. One account, one password, one bootloader — GRUB on UEFI or
BIOS.

**Exit criterion:** a blank disk installs to a desktop that looks and behaves
exactly like the live session, and reboots unaided. Then the same on a machine
with an existing Windows install that must survive (which needs install-alongside
first, so it is phase 4 work).

**Progress:** the first install run, on the full ISO from `86c91e3`, completed
but produced an unbootable disk (the target `/boot` had no kernel or initramfs,
so GRUB stopped at `grub>`). Commit `e4c51f7` fixed the installer; its full ISO
installed to a blank 20 GiB QEMU disk on BIOS and rebooted to the installed
desktop, but left `systemd-networkd-wait-online.service` failed. `7ee0d10`
fixed that with a fresh machine ID and networkd masks in the target; its first
UEFI attempt stopped at `mkfs.fat` because `lsblk` ran before udev exposed the
new partitions. `831c504` added `udevadm settle` and a retry `lsblk` loop. On
`831c504`, the full ISO installed and rebooted unaided on **BIOS** and
**UEFI/OVMF**, and the lite ISO on **UEFI/OVMF**; all three kept the Windows
layout, Halcora wallpaper, Kvantum style and HyperOS-light colours, removed
the live account/autologin/polkit rule/sysusers file, and printed `systemctl
--failed` → `0 loaded units listed.` with a fresh machine ID and masked
networkd units. On `a44e8ef` the full ISO installed on UEFI/OVMF, added the
named `Halcora` NVRAM entry (`grub-install --bootloader-id=Halcora` before the
`--removable` fallback) and the installed disk booted alone with `systemctl
--failed` → `0 loaded units listed.` The exit criterion is met for QEMU on BIOS
and UEFI/OVMF (full and lite, no NIC, no sound); real hardware, Secure Boot,
booting from the named entry itself, lite on BIOS and an install with an
existing Windows disk are still open.

**Risks:** `unsquashfs` from `/run/archiso/bootmnt/halcora/x86_64/airootfs.sfs`,
the 512 MiB ESP and ext4 partitioning, `genfstab`, GRUB installation on UEFI
(named entry plus `--removable` fallback), and the first-boot systemd preset are the parts
that either work or produce an unbootable or degraded system; the last two are
the newest fixes and need real-hardware coverage.

## Phase 2 — The skin

The theme packages, and the layout switcher finally has something to switch to:

- `halcora-lookandfeel-win` (wraps Fluent-kde) — the Windows layout, default.
- `halcora-lookandfeel-macos` (wraps WhiteSur-kde) — the macOS layout, option.
- `halcora-theme-hyperos` — the authored skin, forked from Fluent-kde's geometry
  and recoloured. The only design work in the project.
- Inter — already an Arch package (`inter-font`), so it is in the package
  lists rather than wrapped in a Halcora package.
- `halcora-branding` — our own wallpapers, `os-release` and placeholder branding
  files (a Plymouth splash was deliberately not written).

All eleven packages exist and are installed in images built from the current
tree, including `halcora-branding` (wallpapers, `os-release`, store listing and
placeholder artwork). The 2026.12.30 images built from `831c504` booted live and
were installed in QEMU on 2026-12-30 (full on BIOS and UEFI, lite on UEFI) and
kept the Windows layout with the Halcora wallpaper, Kvantum widget style and
HalcoraHyperOS light shell; see `docs/boot-proof/README.md`. The theme package
pulls in `kvantum`, installs and selects HalcoraHyperOS light and dark Kvantum
themes, and carries the Plasma style recolour verified against the pinned
Fluent-kde tree (all 120 `.svgz` files changed, no mapped Breeze literals, accent
in 85). On `a44e8ef` both layouts were applied in the live QEMU session: the
Windows layout at 1280x800 and 1920x1080 (clock showing) and `halcora-layout
macos` (top bar, app menu, bottom dock, left-side buttons). The shapes are still
Fluent's, and a full pixel-level visual check and the cursor theme are still
untested.

**Exit criterion:** `halcora-layout win` and `halcora-layout macos` both produce
the intended desktop on a freshly installed system, with no manual steps, and
the HyperOS skin is doing the work in both. Both layouts have been applied in
the live QEMU session (`a44e8ef`); the Windows layout also on the installed
systems from `831c504` (full BIOS and UEFI, lite UEFI); the macOS layout on an
installed system and a full pixel-level visual check have not been done.

**Risks:** the HyperOS theme will look like recoloured Fluent long before it
looks like HyperOS. Expected; do not stall the phase waiting for beauty.

## Phase 3 — Hardware and first run

The NVIDIA driver path (ADR-16): `chwd` at install time, plus the NVIDIA boot
entry that already exists. The first-run dialog that asks one question — which
layout — and offers the MiSans download already exists.

The first-run dialog and its MiSans offer appeared and ran in the 2026-12-30
QEMU boots of both full and lite from `86c91e3`, with KDE's Welcome Center
pre-seeded off so it did not cover the dialog; it appeared again on `a44e8ef`
(full on BIOS and UEFI/OVMF, lite on BIOS). The NVIDIA boot entry exists; the
proprietary driver and `chwd` do not (`docs/NVIDIA.md`).

**Exit criterion:** a machine with an RTX 2060 installs, reboots with the
proprietary driver and working suspend, and the user answered at most two
questions.

## Phase 4 — Migration, and the long refinery

`halcora-migrate`: read-only NTFS mount, copy from a fixed list lifted from
migratepc, browser import delegated to the browsers, and a refusal path for dirty
volumes that reads as help rather than an error. The script exists and is in the
image, is wired to the app menu through `halcora-import.desktop`, and was
started in the 2026-12-30 live session (`a44e8ef`), where it reported
`No NTFS partition found`; copying from a real NTFS disk is still untested. Then the unglamorous pile: install-alongside partitioning,
printing, Bluetooth, store curation, and the small hardware things that decide
whether anyone keeps it installed.

**Exit criterion:** someone whose only computer experience is Windows 11 can be
handed a USB stick and be productive without a terminal, and we have a list of
the things that surprised them.

## Explicitly not scheduled

- Translations.
- ARM or non-x86_64.
- Any Windows application compatibility claims.
- A custom store, installer or shell.
- Reproducible builds, a signed repository, update infrastructure. Needed
  eventually; deliberately after the thing exists.
