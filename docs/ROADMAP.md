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

**Risks:** the live account (created by `sysusers.d`, autologged-in by SDDM);
the service symlinks `build.sh` creates; whether disabling `systemd-networkd`
left the live session with no networking. All three are cheap to fix and all
three are invisible until something boots.

## Phase 1 — The installer works

`halcora-install` (ADR-17), offline, unpacking the live image from the squashfs.
Erase-disk only. One account, one password, one bootloader — GRUB on UEFI or
BIOS.

**Exit criterion:** a blank disk installs to a desktop that looks and behaves
exactly like the live session, and reboots unaided. Then the same on a machine
with an existing Windows install that must survive (which needs install-alongside
first, so it is phase 4 work).

**Risks:** this is the highest-risk phase in the project. `unsquashfs` from
`/run/archiso/bootmnt/halcora/x86_64/airootfs.sfs`, the 512 MiB ESP and ext4
partitioning, `genfstab`, GRUB installation on both firmware types, and removing
the live-session leftovers are all things that either work or produce an
unbootable disk.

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

As of the `themes/lookandfeel` merge, everything in this list except branding's
installer wiring exists as a package. CI builds all eleven packages and the
2026.12.27 images include the ten non-branding ones, but **none has been booted
or tried on a desktop**. The theme is a palette, a window decoration, a Kvantum
config and a self-verifying Plasma style recolour; the icons and cursors exist;
the first-run question exists. Branding (wallpapers, `os-release`, placeholder
artwork) remains outside the image on purpose.

**Exit criterion:** `halcora-layout win` and `halcora-layout macos` both produce
the intended desktop on a freshly installed system, with no manual steps, and
the HyperOS skin is doing the work in both.

**Risks:** the HyperOS theme will look like recoloured Fluent long before it
looks like HyperOS. Expected; do not stall the phase waiting for beauty.

## Phase 3 — Hardware and first run

The NVIDIA driver path (ADR-16): `chwd` at install time, plus the NVIDIA boot
entry that already exists. The first-run dialog that asks one question — which
layout — and offers the MiSans download already exists.

**Exit criterion:** a machine with an RTX 2060 installs, reboots with the
proprietary driver and working suspend, and the user answered at most two
questions.

## Phase 4 — Migration, and the long refinery

`halcora-migrate`: read-only NTFS mount, copy from a fixed list lifted from
migratepc, browser import delegated to the browsers, and a refusal path for dirty
volumes that reads as help rather than an error. The script exists and is in the
image; it has never run and has no installer integration. Test it from a
terminal first. Then the unglamorous pile: install-alongside partitioning,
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
