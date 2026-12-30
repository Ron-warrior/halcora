# Fix round: 2026-12-30, build from `a44e8ef`

This round fixed and proved seven items on 2026-12-30. Every QEMU boot used
os-kit ([github.com/Ron-warrior/os-kit](https://github.com/Ron-warrior/os-kit)),
`bin/qemu-boot.py`, for the ISO boot, the serial log and the PNG screendump.

- **Commits on `main` (author and committer `Ron-warrior`):**
  - `23a69cc` — Make the macOS layout a Plasma 6 WhiteSur layout with left-side buttons
  - `ba14f97` — Fix the Windows taskbar clock on Plasma 6
  - `8f9317c` — Recolour all 120 Plasma style files to the HyperOS palette
  - `ad42477` — Wire halcora-migrate into the app menu and fix its volume checks
  - `99600bb` — Add a named Halcora UEFI boot entry and keep the removable fallback
  - `2b9431b` — Rebuild Halcora.exe from the fixed winget error path and test the fallback
  - `5c3e509` — Add NVIDIA and Secure Boot docs, layout clock check and release notes
  - `a44e8ef` — Remove a colour literal from the package notes (the palette guard failed on `5c3e509` because `packages/README.md` contained the accent hex)
- **CI on `a44e8ef`:**
  - Check run [52801478044](https://github.com/Ron-warrior/halcora/actions/runs/52801478044) — **success**
  - ISO run [52801478216](https://github.com/Ron-warrior/halcora/actions/runs/52801478216) — **success**, published 2026-12-30T17:54:33Z; release body starts `Built from a44e8ef73d6cf2eb7f3ec28b4ff906ab48aceb5b.`
  - Windows app run [52800863772](https://github.com/Ron-warrior/halcora/actions/runs/52800863772) — **success** (`5c3e509`; `windows/` did not change in `a44e8ef`)
  - Pages run [52801476793](https://github.com/Ron-warrior/halcora/actions/runs/52801476793) — **success** (`index.html` untouched)
  - The first ISO run [52800863685](https://github.com/Ron-warrior/halcora/actions/runs/52800863685) on `5c3e509` also succeeded; its Check run failed on the palette guard (fixed in `a44e8ef`).
- **Assets from `a44e8ef` (downloaded from the `prealpha` release, `sha256sum -c SHA256SUMS` → both `OK`):**
  - `halcora-full-2026.12.30-x86_64.iso` — 1,992,196,096 bytes — SHA-256 `dd94cfc64e0531b52870cff29b9b0ac0aa43ba5463f9907ea8a5d17b0e3e274d`
  - `halcora-lite-2026.12.30-x86_64.iso` — 1,549,041,664 bytes — SHA-256 `6f8431f5d9e6eccdb3de94f40e18f53ef374ec5e4bf6ecd750ccb011d977812a`
  - `SHA256SUMS` — 202 bytes — SHA-256 `8b6959af7c87e51bf9537e82f56f340d26abd3870a408278c61c25d6a8b2969d`
  - `Halcora.exe` — 65,877,912 bytes, updated 2026-12-30T17:20:08Z — SHA-256 `a82fd68a65353527762ea49677f24f787bfd54a2f68d54793b0c82956952d8c4`

## os-kit

Every QEMU boot used os-kit, https://github.com/Ron-warrior/os-kit, cloned at
`02f8b1264a4ea9ae555a546b27dc95d918938a36`, with `bin/qemu-boot.py` starting the
ISO, writing the serial log and saving the PNG screendump. It was the script's
first real use, and these issues were found and fixed in os-kit (local commit
`9e7ee95`, on top of `02f8b12`; README updated):

1. `screendump` through the HMP monitor needs the path in quotes; an unquoted
   `/tmp/...` path failed with `invalid char '/' in expression`.
2. `screendump` writes PPM unless `-f png` is given, so `.png` files held PPM
   bytes.
3. The monitor reply reader matched the `(qemu)` in the greeting banner and
   returned before the command's own reply arrived.
4. Split OVMF firmware failed off the distro paths: the script now looks for the
   VARS template beside the CODE file (edk2/Ubuntu naming) and accepts
   `--ovmf-vars`.
5. New `--actions FILE` for timed multi-step runs (`wait`, `shot`, `key`,
   `type`, `hmp`, `note`). `key` sends a QEMU key name or chord, `type` sends
   text one key at a time, `hmp` sends a monitor command. That is how the
   first-run answers, installer answers, key presses and multiple screenshots
   were driven in one boot.

The fixed os-kit commit has not been pushed: this environment has no deploy key
for os-kit (`~/.ssh/rk_oskit` is absent; the halcora key is rejected by
os-kit). It still needs to be pushed with author Ron-warrior.

## Test setup

- QEMU 8.2.2 with KVM (QEMU and OVMF unpacked without root), `-m 4096 -smp 2
  -display none -vga std`, no NIC and no sound device. Default resolution
  1280x800; 1920x1080 through `kscreen-doctor
  output.Virtual-1.mode.1920x1080@60`.
- UEFI: OVMF 4 MB (`OVMF_CODE_4M.fd`, Secure Boot off) with a fresh copy of
  `OVMF_VARS_4M.fd` for every boot, so NVRAM changes do not persist between
  boots.
- BIOS: SeaBIOS and the ISO's syslinux menu.
- Disks: blank 20 GiB qcow2 as `/dev/vda` (virtio) for the UEFI install; the
  installed disk was then booted alone with fresh OVMF variables.

## 1. macOS layout (`23a69cc`)

**Cause:** the WhiteSur layout was WhiteSur's Plasma 5 `layout.js`, which uses
the Plasma 5 imperative panel API and does not run on Plasma 6.8; and Plasma 6.8
reads `ButtonsOnLeft` from `contents/layoutdefaults`, not `contents/defaults`.

**Fix:** `halcora-lookandfeel-macos` ships its own serialized Plasma 6 layout
(`halcora-macos-layout.js`): top bar with kickoff, Global Menu appmenu, spacer,
tray, digital clock and show desktop; bottom floating centred dock with
icontasks; Halcora wallpaper. `contents/layoutdefaults` sets `ButtonsOnLeft=XIA`
and an empty `ButtonsOnRight`; all WhiteSur-dark aurorae variants are installed;
`halcora-layout` writes `ButtonsOnLeft` with `kwriteconfig6` for both layouts,
and `Check` guards the Plasma 6 widget names and `ButtonsOnLeft=XIA`.

**Observed (live full ISO, BIOS, `a44e8ef`):**

- Before (`halcora-2026.12.30-fix-macos-01-windows-before-clock-1280x800.png`):
  Windows layout at 1280x800, Windows taskbar at the bottom, clock `18:02` /
  `30 12 2026`.
- After `halcora-layout macos` (`halcora-2026.12.30-fix-macos-02-after-1280x800.png`):
  top bar with kickoff at the left, tray and clock at the right (`18:03`), no
  bottom taskbar, a small floating dock centred at the bottom, Halcora
  wallpaper.
- Dolphin (`halcora-2026.12.30-fix-macos-03-dolphin-buttons-menu.png`):
  red/yellow/green buttons at the top left, Global Menu in the top bar
  (`File Edit View Go Tools Settings Help`), dock at the bottom with the
  Dolphin icon.
- Konsole (`halcora-2026.12.30-fix-macos-04-config-values.png`):
  red/yellow/green buttons at the top left, Konsole's menus in the top bar;
  `kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft`
  → `XIA`; `kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage`
  → `org.halcora.lookandfeel.macos`.

Issue #4 is closed by the docs commit that adds this report.

## 2. Plasma style recolour (`8f9317c`)

**Fix:** a guarded 140-entry case-insensitive map rewrites the colour literals
of the pinned Fluent-kde tree (`44794f2`). The package build asserts: 120
`.svgz` files present, all 120 changed, zero mapped Breeze literals left, the
accent colour present (85 files), and it fails on non-gzip input. An
independent check against the pinned tree gave the same numbers: 120/120 files
differ from upstream, 0 XML errors, 0 mapped Breeze literals, accent in 85
files.

**Observed (live full ISO, BIOS, `a44e8ef`):**

- 1280x800: `halcora-2026.12.30-fix-theme-01-desktop-1280x800.png` (desktop)
  and `halcora-2026.12.30-fix-theme-02-launcher-dolphin-1280x800.png` (Dolphin
  open with the launcher over it; recoloured launcher categories, tray,
  taskbar and Start button; clock `18:07`).
- 1920x1080: `halcora-2026.12.30-fix-theme-03-desktop-1920x1080.png` and
  `halcora-2026.12.30-fix-theme-04-launcher-1920x1080.png` (both 1920 x 1080
  PNGs, taken after `kscreen-doctor output.Virtual-1.mode.1920x1080@60`; clock
  `18:12`).
- This is a colour-literal mapping, not a redraw: Fluent's shapes and
  Kvantum's SVG shapes remain. Not a pixel-level audit.

## 3. Taskbar clock at 1280x800 (`ba14f97`)

**Cause:** the Fluent layout loaded the Plasma 5 plasmoids
`org.kde.plasma.splitdigitalclock` and `org.kde.plasma.win7showdesktop`, which
Plasma 6.8 does not load, so the clock showed no text.

**Fix:** the Windows layout package rewrites them to
`org.kde.plasma.digitalclock` and `org.kde.plasma.showdesktop` and asserts the
result; `Check` guards the rewrite.

**Observed:** `halcora-2026.12.30-fix-macos-01-windows-before-clock-1280x800.png`
shows `18:02` and `30 12 2026` in the Windows taskbar at 1280x800. Other runs
show `18:07` (theme 1280x800), `18:12` (1920x1080), `18:16` and `18:22` (UEFI
live), and `18:39` (installed desktop). The `831c504` install proofs had an
empty clock; this build does not.

## 4. Lite ISO on BIOS

**Observed (released lite ISO from `a44e8ef`, SeaBIOS/syslinux):**

- `halcora-2026.12.30-fix-lite-bios-01-first-run.png`: live desktop with the
  first-run "Windows or macOS?" dialog.
- `halcora-2026.12.30-fix-lite-bios-02-windows-desktop.png`: Windows layout,
  taskbar clock, tray.
- `halcora-2026.12.30-fix-lite-bios-03-os-release.png`: Konsole shows
  `NAME="Halcora"`, `IMAGE_ID=halcora-lite`, `IMAGE_VERSION=2026.12.30`.
- `halcora-2026.12.30-fix-lite-bios-serial.log`: 3,982 bytes of ISOLINUX output.

The `831c504` lite ISO was also booted live on BIOS earlier with the same
result. A lite *install* on BIOS is still untested; the lite install proof is
on UEFI (`831c504`).

## 5. Full ISO on UEFI/OVMF and the named NVRAM entry (`99600bb`)

**Fix:** `halcora-install` now runs `grub-install --target=x86_64-efi
--efi-directory=/boot/efi --bootloader-id=Halcora` first (warn and continue on
failure), then the existing `--removable` install, so firmware gets a named
Halcora entry and the fallback `EFI/BOOT/BOOTX64.EFI` still exists.

**Observed (released full ISO from `a44e8ef`, OVMF 4 MB, fresh vars, blank
20 GiB virtio disk `/dev/vda`):**

- Boot menu: `halcora-2026.12.30-fix-uefi-01-boot-menu.png` — systemd-boot menu
  with `Arch Linux install medium (x86_64, UEFI)` selected, `(NVIDIA)`, `with
  speech`, `(NVIDIA) with speech`, `Reboot Into Firmware Interface`, `Boot in
  9s.`
- Before install: `halcora-2026.12.30-fix-uefi-02-efibootmgr-live-before.png` —
  `BootCurrent: 0001`, `BootOrder: 0000,0001,0002,0003,0004,0005,0006,0007`,
  `Boot0000* UiApp`, `Boot0001* UEFI QEMU DVD-ROM QM00003`; no Halcora entry.
- Installer: launched from the Plasma launcher (Meta, `install`, Enter), answers
  `vda`, `vda`, `Halcora Tester`, `tester`, `halcora2026` twice.
  `halcora-2026.12.30-fix-uefi-03-installer-copying.png` shows the GPT layout
  (`/dev/vda1` 512M EFI System, `/dev/vda2` 19.5G Linux root), `Mounting the
  new system`, `Copying the live system to disk`.
  `halcora-2026.12.30-fix-uefi-04-installer-done.png` shows grub-install's
  `Adding boot menu entry for EFI BootNext: Halcora (Boot0008)` and the end of
  the installer (`==> Finishing`, `Halcora is installed on /dev/vda.`, `Remove
  the installation medium and reboot.`); a Kate welcome window (the second
  launcher search opened Kate instead of Konsole, see the lock note below)
  covers the middle of that screenshot.
- After install, same live session:
  `halcora-2026.12.30-fix-uefi-05-efibootmgr-live-after.png`:
  ```
  BootCurrent: 0001
  Timeout: 0 seconds
  BootOrder: 0008,0000,0001,0002,0003,0004,0005,0006,0007
  Boot0000* UiApp ...
  Boot0008* Halcora  HD(1,GPT,5eb0de95-d56f-43e5-8a0a-325211294b92,0x800,0x100000)/\EFI\Halcora\grubx64.efi
  ```
- Installed disk booted alone with fresh OVMF variables and no ISO:
  `halcora-2026.12.30-fix-uefi-06-sddm-installed.png` (SDDM, `Halcora Tester`),
  `halcora-2026.12.30-fix-uefi-07-installed-desktop.png` (installed desktop,
  Halcora wallpaper, Windows taskbar, clock `18:39`, no first-run dialog) and
  `halcora-2026.12.30-fix-uefi-08-installed-failed-zero.png`
  (`[tester@halcora ~]$ systemctl --failed` → `0 loaded units listed.`).
- `halcora-2026.12.30-fix-uefi-serial.log`: 6,760 bytes of bootloader output.
- With fresh OVMF variables the installed disk boots through the removable
  fallback, not the named entry. Booting *from* the named entry itself (and
  writing it when efivars are read-only) is untested.

**Live screen lock (observed, not fixed in the image):** the live session locks
after about five minutes idle, and the `live` account has no password to unlock
with (the lock screen answers `Unlocking failed`). Two ways to stop it did not
work: writing `Autolock=false` and `LockOnResume=false` to
`~/.config/kscreenlockerrc`, and HMP `mouse_move` nudges. Typing one character
every 70 s into a second window did keep the session awake for the 8-minute
install: in the final run the second Meta → `konsole` search opened Kate, so
the typed dots went into Kate's empty document and the installer window stayed
untouched. The earlier two attempts lost their late screenshots to the lock
screen even though the install completed and the installed disk booted. Users
who start an install and walk away will meet the lock screen.

## 6. NVIDIA and Secure Boot docs (`5c3e509`)

- `docs/NVIDIA.md` (linked from the README): what the image has today (nouveau,
  the second UEFI entry that only blacklists nouveau, no `chwd`, no proprietary
  driver), the planned `chwd` path for single-GPU and hybrid graphics, and
  manual steps to try now. Nothing NVIDIA was run on hardware; the RTX 2060
  target has never booted Halcora.
- `docs/SECURE-BOOT.md` (linked from the README): the ISO and its bootloader
  are unsigned, what that means under Secure Boot, how to enrol your own key,
  and what a signed build would need. All QEMU runs used Secure Boot off.

## 7. Halcora.exe and halcora-migrate (`2b9431b`, `ad42477`)

- **Halcora.exe:** Windows CI run
  [52800863772](https://github.com/Ron-warrior/halcora/actions/runs/52800863772)
  (success) rebuilt and uploaded the asset from the repository: 65,877,912
  bytes, SHA-256
  `a82fd68a65353527762ea49677f24f787bfd54a2f68d54793b0c82956952d8c4`, updated
  2026-12-30T17:20:08Z. Steps that passed include `Self-test the resource
  plan`, `The fallback launcher parses`, `The fallback launcher builds the
  QEMU command line` and `Attach the executable to the prealpha release`. The
  executable's `windows/` code is from `2b9431b` (`5c3e509` only added
  docs/CI), unchanged by `a44e8ef`. **It has never been double-clicked on
  Windows**; `windows/README.md` holds the exact steps and the fallback.
- **halcora-migrate:** new `halcora-import` wrapper and
  `halcora-import.desktop` (**Import Files from Windows**), the live polkit
  rule now allows `/usr/local/bin/halcora-install` and
  `/usr/bin/halcora-migrate`, volume checks use `ntfsinfo -f -m` dirty flag
  (bit 0), `lsblk -prno`, `mount -t ntfs-3g -o ro`, `PKEXEC_UID` support.
  Observed in the live session (`a44e8ef`):
  `halcora-2026.12.30-fix-migrate-01-wiring.png` (`/usr/bin/halcora-migrate`,
  `/usr/bin/halcora-import`, `/usr/share/applications/halcora-import.desktop`
  exist; `halcora-migrate --help` prints usage) and
  `halcora-2026.12.30-fix-migrate-02-import-live.png` (`halcora-import` opened
  a Konsole that printed `No NTFS partition found. Pass the device explicitly,
  for example: halcora-migrate /dev/nvme0n1p3`). Copying from a real NTFS disk
  is untested.

## Still untested (not claimed)

- Real hardware (UEFI or BIOS, full or lite), Secure Boot on or off, network
  with a real link, sound.
- Booting from the named `Halcora` entry itself; writing the entry on read-only
  efivars.
- The macOS layout on real hardware, on an installed system, or on an existing
  Arch Plasma desktop (`install-existing-plasma.sh` has never run); the macOS
  button in the first-run dialog.
- A lite install on BIOS (lite booted live on BIOS; its install was on UEFI).
- `Halcora.exe` double-clicked on Windows; `Halcora-VM.ps1` end to end;
  `halcora-migrate` copying from a real NTFS disk.
- Discover featured listing; wallpaper picker metadata; `copytoram`;
  install-alongside; cursor theme; a pixel-level audit of the skin.
- `iso/README.md` was not updated in this docs round so the push would not
  rebuild the ISO: its "partial" recolour gap item and its installer sentence
  are superseded by this report and `docs/STATE.md`.

## Proof files added (in `docs/boot-proof/`)

- macOS layout: `halcora-2026.12.30-fix-macos-01-windows-before-clock-1280x800.png`,
  `-macos-02-after-1280x800.png`, `-macos-03-dolphin-buttons-menu.png`,
  `-macos-04-config-values.png`
- Plasma style recolour: `halcora-2026.12.30-fix-theme-01-desktop-1280x800.png`,
  `-theme-02-launcher-dolphin-1280x800.png`, `-theme-03-desktop-1920x1080.png`,
  `-theme-04-launcher-1920x1080.png`
- Lite ISO on BIOS: `halcora-2026.12.30-fix-lite-bios-01-first-run.png`,
  `-lite-bios-02-windows-desktop.png`, `-lite-bios-03-os-release.png`,
  `-lite-bios-serial.log`
- Full ISO on UEFI, named NVRAM entry, installed disk:
  `halcora-2026.12.30-fix-uefi-01-boot-menu.png`,
  `-uefi-02-efibootmgr-live-before.png`, `-uefi-03-installer-copying.png`,
  `-uefi-04-installer-done.png`, `-uefi-05-efibootmgr-live-after.png`,
  `-uefi-06-sddm-installed.png`, `-uefi-07-installed-desktop.png`,
  `-uefi-08-installed-failed-zero.png`, `-uefi-serial.log`
- Importer: `halcora-2026.12.30-fix-migrate-01-wiring.png`,
  `-migrate-02-import-live.png`
- This report: `halcora-2026.12.30-fix-notes.md`

The screenshot helper `docs/boot-proof/README.md` also links these files.
