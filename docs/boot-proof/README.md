# Boot proofs

The `ISO` workflow also runs an automated live boot proof with os-kit's
[`bin/qemu-boot.py`](https://github.com/Ron-warrior/os-kit) for the full and
lite ISOs on BIOS and UEFI/OVMF. It waits for `HALCORA_LIVE_READY` from the
live desktop and uploads the serial log and screenshot as the
`halcora-<tier>-<firmware>-live-proof` workflow artifact; `docs/TESTING.md`
has the command and `iso/README.md` describes the job.

## Round 4 live boot proof: 2027-01-01 (commit `23caaba`)

On 2027-01-01 CI run
[`53169248269`](https://github.com/Ron-warrior/halcora/actions/runs/53169248269)
on commit `23caaba2566263cd944735169076d37c9a1c3fa9` booted the live ISOs
with os-kit [`bin/qemu-boot.py`](https://github.com/Ron-warrior/os-kit) for the
full and lite ISOs on BIOS and UEFI/OVMF. All four legs passed: the harness
saw the serial marker `HALCORA_LIVE_READY` from the live desktop and verified
a desktop screenshot. The four workflow artifacts are
`halcora-full-bios-live-proof`, `halcora-full-uefi-live-proof`,
`halcora-lite-bios-live-proof` and `halcora-lite-uefi-live-proof`; each
holds `live.log`, `live-desktop.png` and `actions.txt`. The job uses the
os-kit pin `452a2cd53f703cb81e698cb9960cc47063ae8575` from
`scripts/os-kit.sh`.

## Fix round: 2026-12-30 (build from `a44e8ef`)

The full report is
[halcora-2026.12.30-fix-notes.md](halcora-2026.12.30-fix-notes.md). All boots
used os-kit, https://github.com/Ron-warrior/os-kit, `bin/qemu-boot.py`.

| Item | What was seen | Proof |
|---|---|---|
| macOS layout | Live full ISO, BIOS: Windows layout before, then `halcora-layout macos` gives a top bar (kickoff, Global Menu app menu, tray, clock), no bottom taskbar, a bottom floating dock, and red/yellow/green buttons at the top left of Dolphin and Konsole; `ButtonsOnLeft=XIA`, `LookAndFeelPackage=org.halcora.lookandfeel.macos` | [01-before](halcora-2026.12.30-fix-macos-01-windows-before-clock-1280x800.png), [02-after](halcora-2026.12.30-fix-macos-02-after-1280x800.png), [03-dolphin](halcora-2026.12.30-fix-macos-03-dolphin-buttons-menu.png), [04-config](halcora-2026.12.30-fix-macos-04-config-values.png) |
| Plasma style recolour, 120/120 | Live full ISO, BIOS: Windows layout at 1280x800, and at 1920x1080 after `kscreen-doctor output.Virtual-1.mode.1920x1080@60`, with the launcher open. Package build: 120/120 `.svgz` changed, 0 mapped Breeze literals, accent in 85 files | [desktop 1280](halcora-2026.12.30-fix-theme-01-desktop-1280x800.png), [launcher 1280](halcora-2026.12.30-fix-theme-02-launcher-dolphin-1280x800.png), [desktop 1920](halcora-2026.12.30-fix-theme-03-desktop-1920x1080.png), [launcher 1920](halcora-2026.12.30-fix-theme-04-launcher-1920x1080.png) |
| Clock at 1280x800 | Windows taskbar shows `18:02` / `30 12 2026` (also `18:07`, `18:12`, `18:16`, `18:22`, `18:39`, `19:13` in other runs) | [windows before](halcora-2026.12.30-fix-macos-01-windows-before-clock-1280x800.png) |
| Lite ISO on BIOS | Live lite ISO from `a44e8ef`: first-run dialog, Windows desktop with clock, `IMAGE_ID=halcora-lite`, `IMAGE_VERSION=2026.12.30`; 3,982-byte syslinux serial log | [01](halcora-2026.12.30-fix-lite-bios-01-first-run.png), [02](halcora-2026.12.30-fix-lite-bios-02-windows-desktop.png), [03](halcora-2026.12.30-fix-lite-bios-03-os-release.png), [serial](halcora-2026.12.30-fix-lite-bios-serial.log) |
| Full ISO on UEFI, named NVRAM entry | Live full ISO on OVMF: systemd-boot menu; `efibootmgr -v` before install has no Halcora entry; the installer on a 20 GiB disk finishes; `efibootmgr -v` then shows `BootOrder: 0008,0000,...` and `Boot0008* Halcora .../\EFI\Halcora\grubx64.efi`; the installed disk boots alone (SDDM, desktop, `systemctl --failed` → `0 loaded units listed.`) | [01 menu](halcora-2026.12.30-fix-uefi-01-boot-menu.png), [02 before](halcora-2026.12.30-fix-uefi-02-efibootmgr-live-before.png), [03 copying](halcora-2026.12.30-fix-uefi-03-installer-copying.png), [04 done](halcora-2026.12.30-fix-uefi-04-installer-done.png), [05 after](halcora-2026.12.30-fix-uefi-05-efibootmgr-live-after.png), [06 sddm](halcora-2026.12.30-fix-uefi-06-sddm-installed.png), [07 desktop](halcora-2026.12.30-fix-uefi-07-installed-desktop.png), [08 failed](halcora-2026.12.30-fix-uefi-08-installed-failed-zero.png), [serial](halcora-2026.12.30-fix-uefi-serial.log) |
| NVIDIA and Secure Boot docs | `docs/NVIDIA.md` and `docs/SECURE-BOOT.md`, linked from the README (commit `5c3e509`) | — |
| Halcora.exe and halcora-migrate | Windows CI run 52800863772 rebuilt the release asset (65,877,912 bytes, SHA-256 `a82fd68a...`); in the live session `halcora-migrate`, `halcora-import` and the desktop entry exist, `--help` works, and `halcora-import` opens a Konsole that prints `No NTFS partition found` | [01 wiring](halcora-2026.12.30-fix-migrate-01-wiring.png), [02 import](halcora-2026.12.30-fix-migrate-02-import-live.png) |

Known limits of this round: the installer-done screenshot has a Kate window
covering its middle (the second launcher search opened Kate), the Plasma and
Kvantum shapes are still Fluent's, and the live screen locks after five minutes
idle (the runs worked around it, the image does not). Real hardware, Secure
Boot, network, sound, booting from the named entry itself, a lite install on
BIOS, `Halcora.exe` on Windows and copying from a real NTFS disk are untested.

## Clean install proof: 2026-12-30 rebuild (commit 831c504)

On 2026-12-30 the 2026.12.30 images rebuilt from commit
`831c5043daf4032bcdc27858aac21aba06d9b77e` were installed in QEMU/KVM and
rebooted. The full image was installed on **BIOS/syslinux** and on
**UEFI/OVMF**; the lite image was installed on **UEFI/OVMF**. All three
installed systems booted through GRUB and SDDM to the installed Plasma 6
Wayland desktop with **`systemctl --failed` showing `0 loaded units listed.`**,
the Windows layout, Halcora wallpaper, Kvantum widgets and HyperOS-light
colours kept, and no live leftovers.

This follows the previous install proof (`e4c51f7`, recorded in
[e4c51f7-install-notes.md](e4c51f7-install-notes.md)), where the install
completed and rebooted but the installed system left
`systemd-networkd-wait-online.service` failed.

- **Commits on `main` for this round:**
  - `7ee0d108d5509286d231d2af650836d9d5015327` — run
    `systemd-machine-id-setup` in the target before unmount, mask
    `systemd-networkd.service`, `systemd-networkd.socket` and
    `systemd-networkd-wait-online.service` in the target so systemd's preset
    policy cannot re-enable them, and pick the UEFI ESP/root partitions by
    partition number.
  - `831c5043daf4032bcdc27858aac21aba06d9b77e` — after `sfdisk`, run
    `udevadm settle` and retry `lsblk` until the new partition block devices
    exist. The first UEFI attempt on the `7ee0d10` build hit this race: sfdisk
    created `/dev/vda1` and `/dev/vda2` but `lsblk` ran before udev showed
    them, so the ESP path was empty and `mkfs.fat` printed
    `mkfs.fat: unable to open : No such file or directory`
    ([halcora-2026.12.30-proof-uefi-fail-mkfs.png](halcora-2026.12.30-proof-uefi-fail-mkfs.png)).
- **CI for the final commit `831c504`:**
  - Check run
    [52719010423](https://github.com/Ron-warrior/halcora/actions/runs/52719010423)
    **success** (09:14:07–09:15:03 UTC).
  - ISO run
    [52719010366](https://github.com/Ron-warrior/halcora/actions/runs/52719010366)
    **success** (created 09:14:07, completed 09:42:41 UTC): Build lite ISO job
    `163159774470` success 09:14:21–09:30:16 UTC; Build full ISO job
    `163159774002` success 09:14:14–09:38:00 UTC; Publish prealpha release job
    `163172710370` success 09:38:06–09:42:40 UTC. Release updated 09:42:38 UTC;
    its body starts `Built from 831c5043daf4032bcdc27858aac21aba06d9b77e.`
  - Earlier `7ee0d10` CI: Check run `52709691286` success; ISO run `52709691315`
    success (completed 09:39:26 UTC). Its full ISO was installed on BIOS cleanly
    and used for the failed first UEFI attempt above.
- **Assets from `831c504` (final, verified against `SHA256SUMS` with
  `sha256sum -c` → both `OK`):**
  - `halcora-full-2026.12.30-x86_64.iso` — **1,992,196,096 bytes** (1.86 GiB),
    SHA-256
    `d3193b726fb078ea53a94bbe1ba610a6ed86297d8714eaab4dc081dc1c6bc2b5`
  - `halcora-lite-2026.12.30-x86_64.iso` — **1,549,041,664 bytes** (1.44 GiB),
    SHA-256
    `7002a89f0f1fffb8c535ee1bcddb92ce4b53e7d014b57da8ae24a99763155448`
  - `SHA256SUMS` — 202 bytes, SHA-256
    `8ef724dbee19aca6def9d0ace1a7e54bca1f88acbee8ec94a8a9a962998a6bb2`
  - `Halcora.exe` unchanged from `3657967` — 65,877,761 bytes, SHA-256
    `2817443f9bca8fe96276b9fc07e71bbef87c589ca0c0dd244c36dc2129533623`.
- **Detailed notes:** [831c504-install-notes.md](831c504-install-notes.md).

## Test setup

- QEMU 8.2.2 with KVM, headless, `-machine q35 -accel kvm -cpu host -m 4096
  -smp 2 -vga std -display none -nic none`; HMP `screendump` framebuffer captures
  converted from PPM to PNG at 1280x800. No NIC, no sound device.
- Each run used a fresh blank 20 GiB qcow2 disk as `/dev/vda` (virtio), booted
  live with `-cdrom <iso> -boot d` (BIOS) or `-boot order=d,menu=on` (UEFI), then
  booted alone with `-boot c` / `-boot order=c` and **no ISO**.
- UEFI used OVMF 4 MB firmware (edk2 2024.02, Secure Boot off):
  `OVMF_CODE_4M.fd` as read-only pflash and a **fresh copy of
  `OVMF_VARS_4M.fd`** for every boot (live and installed).
- The live first-run answers were **Windows**, then **No** to MiSans, in every
  run. **Install Halcora** was started from the Plasma launcher (Meta, typed
  `install`, Enter) as the normal passwordless live user; it opened a Konsole
  window without asking for a password.

## Prompts and answers (identical in all runs)

| Prompt | Answer |
|---|---|
| `Disk to ERASE (for example sda or nvme0n1):` | `vda` |
| `Type the disk name again to confirm (vda):` | `vda` |
| `Your name shown on the login screen:` | `Halcora Tester` |
| `Username (lowercase letters, digits, dashes):` | `tester` |
| `Password:` | `halcora2026` |
| `Password again:` | `halcora2026` |

No other prompts appeared; passwords were not echoed. On the installed system
the login password was `halcora2026`.

## Result 1 — full ISO on BIOS (QEMU/KVM, syslinux)

VM started 09:55:14 UTC (after a runner restart stopped the first attempt before
the installer started); live desktop with the first-run dialog at 09:57:17 UTC
(~123 s). Chose Windows at 09:57:38, No to MiSans at 09:57:46, opened **Install
Halcora** at 09:58:09; final password at 09:58:48; `Halcora is installed on
/dev/vda.` captured at 10:00:12 UTC. The disk booted alone at 10:00:33 UTC: GRUB
`Booting 'Halcora Linux'`, SDDM showing **Halcora Tester** at 10:01:20 UTC; the
password was entered at 10:01:38 UTC and the installed desktop followed.

`systemctl --failed` on the installed system (10:02 UTC,
[halcora-2026.12.30-proof-bios-16-failed-zero.png](halcora-2026.12.30-proof-bios-16-failed-zero.png)):

```
  UNIT LOAD ACTIVE SUB DESCRIPTION

0 loaded units listed.
```

Also printed in that capture: `failed count: 0`, `preset lines: 0` (no
`Applying preset policy.` in the journal), `machine-id:
b8cde68ad2694687ae832ccbf3a951d7`, and `masked` for all three networkd units.
`journalctl -b -p err` showed only the KVM host line `virt/tdx: TDX not
supported by the host platform`.

Screenshots:

1. [01-first-run](halcora-2026.12.30-proof-bios-01-first-run.png) — live
   desktop, **Welcome to Halcora** dialog, stock KDE wallpaper before the layout
   is chosen, no KDE Welcome Center covering it.
2. [02-misans](halcora-2026.12.30-proof-bios-02-misans.png) — MiSans question;
   chose **No**.
3. [03-windows-live](halcora-2026.12.30-proof-bios-03-windows-live.png) — live
   desktop after choosing Windows: Halcora wallpaper and Windows-style taskbar.
4. [04-launcher](halcora-2026.12.30-proof-bios-04-launcher.png) — launcher with
   `install` typed and **Install Halcora** highlighted.
5. [05-disk-prompt](halcora-2026.12.30-proof-bios-05-disk-prompt.png) —
   installer window, disk list (`vda 20G virtio`) and disk prompt.
6. [06-confirm-disk](halcora-2026.12.30-proof-bios-06-confirm-disk.png),
   [07-name-prompt](halcora-2026.12.30-proof-bios-07-name-prompt.png),
   [08-username-prompt](halcora-2026.12.30-proof-bios-08-username-prompt.png),
   [09-password-prompt](halcora-2026.12.30-proof-bios-09-password-prompt.png),
   [10-password-again](halcora-2026.12.30-proof-bios-10-password-again.png) —
   each prompt after the previous answer.
7. [11-copying](halcora-2026.12.30-proof-bios-11-copying.png) — `unsquashfs`
   copying the live system.
8. [12-install-complete](halcora-2026.12.30-proof-bios-12-install-complete.png)
   — `Initcpio image generation successful`, `Installing for i386-pc platform.`,
   `Found linux image: /boot/vmlinuz-linux`, `Found initrd image:
   /boot/initramfs-linux.img`, `Halcora is installed on /dev/vda.`
9. [13-grub](halcora-2026.12.30-proof-bios-13-grub.png),
   [14-sddm](halcora-2026.12.30-proof-bios-14-sddm.png) — installed disk alone:
   GRUB `Booting 'Halcora Linux'`, then SDDM with **Halcora Tester**.
10. [15-installed-desktop](halcora-2026.12.30-proof-bios-15-installed-desktop.png)
    — installed desktop: Halcora wallpaper, light Windows-style taskbar with
    Start and tray, no first-run dialog.
11. [16-failed-zero](halcora-2026.12.30-proof-bios-16-failed-zero.png) — the
    `systemctl --failed` capture above.
12. [17-errors-wants](halcora-2026.12.30-proof-bios-17-errors-wants.png) —
    error log (only the TDX line) and systemd wants: NetworkManager, sshd,
    remote-fs, ModemManager, systemd-resolved; the three networkd units are
    symlinks to `/dev/null`.
13. [18-config](halcora-2026.12.30-proof-bios-18-config.png) —
    `NAME="Halcora"`, `IMAGE_ID=halcora-full`, `IMAGE_VERSION=2026.12.30`;
    `widgetStyle=kvantum`; `ColorScheme=HalcoraHyperOSLight`; Plasma theme
    `HalcoraHyperOS`; `Image=file:///usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`;
    first-run marker owned by `tester`, mtime 09:56 UTC (from the live session).
14. [19-leftovers](halcora-2026.12.30-proof-bios-19-leftovers.png) —
    `live: none`; `/home` holds only `tester`; `/etc/sysusers.d` empty;
    `/etc/sddm.conf.d/10-halcora.conf` only `NumLock=on` and `Theme
    Current=breeze`; root shell `/usr/bin/bash`; groups network, wheel, audio,
    storage, video; `/boot` has `grub`, `initramfs-linux.img`, `vmlinuz-linux`.
15. [20-sudo](halcora-2026.12.30-proof-bios-20-sudo.png) — with `sudo`:
    `/etc/polkit-1/rules.d` and `/etc/sysusers.d` empty, no
    `/etc/systemd/system/sddm.service.d`.
16. [21-dolphin](halcora-2026.12.30-proof-bios-21-dolphin.png) — Dolphin on the
    installed desktop.

## Result 2 — full ISO on UEFI/OVMF

Launch 10:06:08 UTC; OVMF and the systemd-boot menu (default entry + `(NVIDIA)`,
15 s countdown) captured at 10:06:18 UTC; live first-run desktop at 10:08:20 UTC.
Chose Windows at 10:08:39, No to MiSans at 10:08:46, opened **Install Halcora**;
final password at 10:09:51 UTC. The installer printed the GPT layout
(`/dev/vda1` 512M EFI System, `/dev/vda2` 19.5G Linux root), formatted both
partitions, copied 433,233 blocks, ran `Initcpio image generation successful`,
`Installing the bootloader (uefi)`, `Installing for x86_64-efi platform.`,
`Installation finished. No error reported.`, `Found linux image:
/boot/vmlinuz-linux`, `Found initrd image: /boot/initramfs-linux.img`, and
`Halcora is installed on /dev/vda.` (10:12:50 UTC capture).

The VM was quit; the same disk was booted alone with a **fresh OVMF vars copy,
no ISO**, at 10:13:08 UTC. The UEFI GRUB menu showed **Halcora Linux**; SDDM
showed **Halcora Tester** at 10:14:01 UTC; the password was entered at 10:14:20
UTC and the installed UEFI desktop was reached. `systemctl --failed` again
printed:

```
  UNIT LOAD ACTIVE SUB DESCRIPTION

0 loaded units listed.
```

with `failed count: 0`, `preset lines: 0`, `machine-id:
e263333ecd5e470b9a29ce754cbf652c`, and `masked` for the three networkd units. The desktop and config checks matched
BIOS: Halcora wallpaper, `ColorScheme=HalcoraHyperOSLight`, Plasma theme
`HalcoraHyperOS`, `widgetStyle=kvantum`, wallpaper path, first-run marker mtime
10:07 UTC (copied from the live session), no `live` user, empty
`/etc/sysusers.d` and `/etc/polkit-1/rules.d`, no `ssdm.service.d`, root shell
`/usr/bin/bash`, `/boot/efi/EFI/BOOT/BOOTX64.EFI` present (1,679,936 bytes),
`/boot/efi` vfat 512M and `/` ext4 19.5G in `lsblk` and `/etc/fstab`,
`/sys/firmware/efi` present. `efibootmgr` shows **no persistent "Halcora" NVRAM
entry**: `grub-install --removable` wrote the fallback path
`\EFI\BOOT\BOOTX64.EFI`, which OVMF's default boot order found. `journalctl -b
-p err` showed only the TDX line.

Screenshots:

1. [01-boot-menu](halcora-2026.12.30-proof-uefi-01-boot-menu.png) — OVMF
   systemd-boot menu: `Arch Linux install medium (x86_64, UEFI)`, the (NVIDIA)
   entry and the speech entries, 15 s countdown.
2. [02-first-run](halcora-2026.12.30-proof-uefi-02-first-run.png),
   [03-misans](halcora-2026.12.30-proof-uefi-03-misans.png) — live UEFI first
   run and MiSans question (answered No).
3. [04-windows-live](halcora-2026.12.30-proof-uefi-04-windows-live.png),
   [05-launcher](halcora-2026.12.30-proof-uefi-05-launcher.png) — Windows
   layout applied, launcher with **Install Halcora** highlighted.
4. [06-disk-prompt](halcora-2026.12.30-proof-uefi-06-disk-prompt.png) through
   [11-password-again](halcora-2026.12.30-proof-uefi-11-password-again.png) —
   the same six prompts and answers
   ([07-confirm-disk](halcora-2026.12.30-proof-uefi-07-confirm-disk.png),
   [08-name-prompt](halcora-2026.12.30-proof-uefi-08-name-prompt.png),
   [09-username-prompt](halcora-2026.12.30-proof-uefi-09-username-prompt.png),
   [10-password-prompt](halcora-2026.12.30-proof-uefi-10-password-prompt.png)).
5. [12-copying](halcora-2026.12.30-proof-uefi-12-copying.png),
   [13-install-complete](halcora-2026.12.30-proof-uefi-13-install-complete.png)
   — UEFI partitioning, copying, `Installing for x86_64-efi platform.` and
   `Halcora is installed on /dev/vda.`
6. [14-grub](halcora-2026.12.30-proof-uefi-14-grub.png),
   [15-sddm](halcora-2026.12.30-proof-uefi-15-sddm.png),
   [16-installed-desktop](halcora-2026.12.30-proof-uefi-16-installed-desktop.png)
   — installed disk alone on OVMF: GRUB **Halcora Linux**, SDDM **Halcora
   Tester**, installed desktop with Halcora wallpaper and Windows taskbar.
7. [17-failed-zero](halcora-2026.12.30-proof-uefi-17-failed-zero.png) —
   `0 loaded units listed.`, `failed count: 0`, `preset lines: 0`, machine-id,
   three masked units.
8. [18-installed-efi](halcora-2026.12.30-proof-uefi-18-installed-efi.png) —
   `/sys/firmware/efi`, `bootctl status`, `lsblk`, `/etc/fstab` (ESP vfat
   mounted at `/boot/efi`, ext4 root).
9. [19-errors-wants](halcora-2026.12.30-proof-uefi-19-errors-wants.png),
   [20-esp-files](halcora-2026.12.30-proof-uefi-20-esp-files.png) — error log,
   wants, `BOOTX64.EFI` and `efibootmgr`.
10. [21-config](halcora-2026.12.30-proof-uefi-21-config.png),
    [22-leftovers](halcora-2026.12.30-proof-uefi-22-leftovers.png),
    [23-sudo](halcora-2026.12.30-proof-uefi-23-sudo.png),
    [24-dolphin](halcora-2026.12.30-proof-uefi-24-dolphin.png) — branding,
    Kvantum/HyperOS/wallpaper, no live leftovers, Dolphin.

## Result 3 — lite ISO on UEFI/OVMF

Launch 10:20:28 UTC; OVMF menu and live first-run desktop at 10:22:36 UTC (the
first-run dialog showed over the stock wallpaper with the live taskbar fully
loaded); chose Windows at 10:22:50, No to MiSans at 10:22:57; **Install Halcora**
opened; final password at 10:24:01 UTC; the installer copied 171,826 files and
finished at 10:25:59 UTC with `Initcpio image generation successful`,
`Installing for x86_64-efi platform. Installation finished. No error reported.`
and `Halcora is installed on /dev/vda.` The disk was booted alone with fresh
OVMF vars, no ISO, at 10:26:16 UTC; GRUB **Halcora Linux**, SDDM **Halcora
Tester** (10:27:10 UTC), password at 10:27:30 UTC, installed desktop. On the
installed lite system `systemctl --failed` printed:

```
  UNIT LOAD ACTIVE SUB DESCRIPTION

0 loaded units listed.
```

with `failed count: 0`, `preset lines: 0`, machine-id
`7210af6f25de43a0b28b3ac29ff667f4`, three masked units,
`NAME="Halcora"`, `IMAGE_ID=halcora-lite`, `IMAGE_VERSION=2026.12.30`,
`widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight`, plasma theme
`HalcoraHyperOS`, the Halcora wallpaper path, `live: none`, empty
`/etc/sysusers.d`, `10-halcora.conf` and `/boot/efi/EFI/BOOT/BOOTX64.EFI`.

Screenshots:

1. [01-boot-menu](halcora-2026.12.30-proof-lite-01-boot-menu.png),
   [02-first-run](halcora-2026.12.30-proof-lite-02-first-run.png),
   [03-misans](halcora-2026.12.30-proof-lite-03-misans.png) — UEFI boot menu,
   lite live first run and MiSans question.
2. [04-windows-live](halcora-2026.12.30-proof-lite-04-windows-live.png),
   [05-launcher](halcora-2026.12.30-proof-lite-05-launcher.png),
   [06-disk-prompt](halcora-2026.12.30-proof-lite-06-disk-prompt.png) — Windows
   layout applied, **Install Halcora** selected, installer disk prompt (same
   answers as the table above).
3. [07-install-complete](halcora-2026.12.30-proof-lite-07-install-complete.png)
   — lite UEFI install complete (`Halcora is installed on /dev/vda.`).
4. [08-grub](halcora-2026.12.30-proof-lite-08-grub.png),
   [09-sddm](halcora-2026.12.30-proof-lite-09-sddm.png),
   [10-installed-desktop](halcora-2026.12.30-proof-lite-10-installed-desktop.png)
   — installed lite disk alone on OVMF: GRUB, SDDM, installed desktop.
5. [11-failed-zero](halcora-2026.12.30-proof-lite-11-failed-zero.png),
   [12-config-leftovers](halcora-2026.12.30-proof-lite-12-config-leftovers.png)
   — `systemctl --failed`, machine-id, masked units, `IMAGE_ID=halcora-lite`,
   Kvantum/HyperOS/wallpaper, no live leftovers, `BOOTX64.EFI`.

## Proven

- The `831c504` full ISO installs on **BIOS** and on **UEFI/OVMF**, and both
  installed disks boot alone through GRUB and SDDM to the installed Plasma 6
  Wayland desktop.
- The `831c504` lite ISO installs on **UEFI/OVMF** and boots alone to the
  installed lite desktop.
- **`systemctl --failed` prints `0 loaded units listed.`** on all three
  installed systems; the journal has no `Applying preset policy.` line; a fresh
  32-hex `/etc/machine-id` exists; `systemd-networkd.service`,
  `systemd-networkd.socket` and `systemd-networkd-wait-online.service` are
  masked. The previous failed unit is fixed.
- The installed systems keep the Windows layout, Halcora wallpaper, Kvantum
  widget style, HalcoraHyperOSLight colour scheme and HalcoraHyperOS Plasma
  theme, and the first-run marker from the live session; no first-run dialog
  appears on the installed desktop.
- On UEFI, the disk has a 512 MiB vfat ESP mounted at `/boot/efi` and an ext4
  root partition; `/boot/efi/EFI/BOOT/BOOTX64.EFI` exists and OVMF boots it with
  no NVRAM entry. `grub-install --removable` does not add a named "Halcora"
  NVRAM entry.
- Live leftovers are removed on both firmware types and both tiers: no `live`
  account, `/home` holds only `tester`, `/etc/sysusers.d` and
  `/etc/polkit-1/rules.d` are empty, no `/etc/systemd/system/sddm.service.d`,
  and `/etc/sddm.conf.d/10-halcora.conf` contains only `NumLock=on` and
  `Theme Current=breeze`. Root's shell is `/usr/bin/bash`; SDDM has no
  autologin; `sudo` works.

## Still broken / not tested

- **No failed systemd unit remains** in the three installed QEMU systems. The
  only error-level journal line is the KVM host message `virt/tdx: TDX not
  supported by the host platform`. Non-fatal messages: mkinitcpio
  `sd-vconsole: "/etc/vconsole.conf" not found, will use default values` and
  GRUB's `os-prober will not be executed to detect other bootable partitions`
  (single-OS install).
- **No named UEFI NVRAM boot entry.** `--removable` relies on the firmware's
  fallback path `\EFI\BOOT\BOOTX64.EFI`; OVMF boots it, but firmware that only
  boots named NVRAM entries was not tested. A second `grub-install` with an
  NVRAM entry when `efivars` is writable is a follow-up.
- **Real hardware and Secure Boot:** untested; the images are unsigned and all
  runs used Secure Boot off. NVIDIA/`chwd` is not implemented or tested.
- **Network with a real link and sound:** untested; the VM had `-nic none` and
  no sound device. NetworkManager is enabled; networkd is masked.
- **macOS layout:** not applied or tested.
- **Lite on BIOS/syslinux:** not tested (lite was installed and booted on UEFI;
  full was tested on both BIOS and UEFI).
- **`copytoram` squashfs path and the live-disk guard:** code exists, not
  exercised by these `-cdrom` runs.
- **Discover listing, wallpaper picker metadata and manual Welcome Center
  launch:** untested.
- **Windows launcher / migration / existing Plasma:** `Halcora.exe` not
  double-clicked, `halcora-migrate` did not run on NTFS,
  `packages/install-existing-plasma.sh` did not run.
- **Install-alongside:** not supported; the installer erases the named disk.
- **Cosmetic:** the Windows-style taskbar in the 1280x800 installed captures
  shows no clock/date text (same as the previous proof). The Plasma style
  recolour is still partial (41 of 120 `.svgz` untouched); the captures show
  the HyperOS-light shell, not a pixel-level audit.
- **Note on the release body:** the `prealpha` release body was written by the
  `831c504` ISO workflow and still says the macOS layout, network, sound, real
  hardware and Secure Boot are untested; it predates the UEFI proof recorded
  here.

## Earlier reports (history)

- **Install proof on `e4c51f7` (2026-12-30):**
  [e4c51f7-install-notes.md](e4c51f7-install-notes.md) and
  `halcora-2026.12.30-install-*.png` / `-install-fail-*.png`. First run on
  `86c91e3` left an unbootable disk; `e4c51f7` fixed it; installed system left
  `systemd-networkd-wait-online.service` failed.
- **Live boots on `86c91e3` (2026-12-30):**
  [86c91e3-boot-notes.md](86c91e3-boot-notes.md) and
  `halcora-2026.12.30-final-*.png`.
- **Earlier boots (`f3e282a`, `3657967`):**
  [f3e282a-boot-notes.md](f3e282a-boot-notes.md) and the
  `halcora-2026.12.30-rebuild-*.png` / `halcora-2026.12.30-0*.png` captures.

## Reproduction

Download and verify the `831c504` assets:

    curl -LO https://github.com/Ron-warrior/halcora/releases/download/prealpha/halcora-full-2026.12.30-x86_64.iso
    curl -LO https://github.com/Ron-warrior/halcora/releases/download/prealpha/halcora-lite-2026.12.30-x86_64.iso
    curl -LO https://github.com/Ron-warrior/halcora/releases/download/prealpha/SHA256SUMS
    sha256sum -c SHA256SUMS

BIOS or UEFI live VM with a blank disk (UEFI adds the two pflash drives and
`-boot order=d,menu=on`):

    qemu-img create -f qcow2 halcora-disk.qcow2 20G
    qemu-system-x86_64 \
      -machine q35 -accel kvm -cpu host \
      -m 4096 -smp 2 -vga std -display none -nic none \
      -drive file=halcora-disk.qcow2,if=virtio,format=qcow2 \
      -cdrom halcora-full-2026.12.30-x86_64.iso -boot d -no-reboot \
      -monitor unix:/tmp/halcora-monitor.sock,server,nowait \
      -serial file:/tmp/halcora-serial.log

For UEFI, use `/usr/share/OVMF/OVMF_CODE_4M.fd` as read-only pflash and a fresh
copy of `OVMF_VARS_4M.fd` as writable pflash, plus `-boot order=d,menu=on`.
First-run: `ret` (Windows), `right` then `ret` (No to MiSans); open the
launcher with `meta_l`, type `install`, press `ret`. The six installer answers
are in the table above. Quit QEMU, then boot the same disk with `-boot c`
(`-boot order=c` and a fresh OVMF vars copy for UEFI) and no `-cdrom`; log in
with `tester` / `halcora2026`.
