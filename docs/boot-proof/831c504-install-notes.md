# Install proof notes — commit 831c504

Clean install and reboot proof in QEMU/KVM on 2026-12-30 for the 2026.12.30
images rebuilt from commit `831c5043daf4032bcdc27858aac21aba06d9b77e`. Three
installed systems were tested, each on a fresh blank 20 GiB qcow2 disk as
`/dev/vda` (virtio), with no NIC, no sound device, BIOS/syslinux or UEFI/OVMF:

1. **full ISO on BIOS** — installed, rebooted alone, desktop, `systemctl
   --failed` clean, no live leftovers.
2. **full ISO on UEFI/OVMF** — installed (`Installing for x86_64-efi platform.
   Installation finished. No error reported.`), rebooted alone with fresh OVMF
   vars, GRUB **Halcora Linux**, desktop, `systemctl --failed` clean.
3. **lite ISO on UEFI/OVMF** — installed, rebooted alone with fresh OVMF vars,
   GRUB, desktop, `systemctl --failed` clean, `IMAGE_ID=halcora-lite`.

In every run the live answers were **Windows**, then **No** to MiSans, and the
installer answers were `vda`, `vda`, `Halcora Tester`, `tester`, `halcora2026`,
`halcora2026`.

## Commits and CI

- `7ee0d108d5509286d231d2af650836d9d5015327` — **Generate a fresh machine ID
  in the target and mask networkd.** Runs `systemd-machine-id-setup` inside
  `arch-chroot` before unmount, masks `systemd-networkd.service`,
  `systemd-networkd.socket` and `systemd-networkd-wait-online.service` in the
  target, removes the target's `/var/lib/dbus/machine-id` so setup cannot reuse
  it, picks UEFI ESP/root by partition number (`lsblk -lnpo PATH,PARTN`), and
  updates `iso/README.md` and the ISO release body.
  - Check run `52709691286` **success** (08:13:27–08:14:28 UTC).
  - ISO run `52709691315` **success** (completed 09:39:26 UTC; full job
    `163128592385` 08:13:49–08:35:16, lite job `163128592823` 08:13:34–08:33:19,
    publish job `163139649776` 08:35:22–09:39:25). Published full ISO SHA-256
    `82df0fab…8cfc8`, lite `4217dc03…22716`.
  - On this build a full ISO BIOS install and boot succeeded cleanly
    (`systemctl --failed` 0 units, machine-id
    `aae6fc9672c54be1ba1a7b8aa6ab15ef`), but the **first UEFI attempt failed**:
    `sfdisk` created `/dev/vda1` (512M EFI System) and `/dev/vda2` (19.5G Linux
    root), then `lsblk` ran before udev exposed the new partitions, so the ESP
    path was empty and the installer stopped at `mkfs.fat: unable to open : No
    such file or directory`
    ([halcora-2026.12.30-proof-uefi-fail-mkfs.png](halcora-2026.12.30-proof-uefi-fail-mkfs.png)).
- `831c5043daf4032bcdc27858aac21aba06d9b77e` — **Wait for new partition devices
  after sfdisk.** Adds a `wait_part` helper: `udevadm settle` then retry
  `lsblk -lnpo PATH,PARTN` up to 20 times (0.5 s apart) until the partition
  with the requested number is a block device; used for the UEFI ESP/root and
  the single BIOS root partition. `bash -n` passed before pushing.
  - Check run `52719010423` **success** (09:14:07–09:15:03 UTC).
  - ISO run `52719010366` **success** (created 09:14:07, completed 09:42:41
    UTC): Build lite ISO job `163159774470` success 09:14:21–09:30:16 UTC;
    Build full ISO job `163159774002` success 09:14:14–09:38:00 UTC; Publish
    prealpha release job `163172710370` success 09:38:06–09:42:40 UTC.
  - Release `prealpha` updated 2026-12-30T09:42:38Z; body first line `Built from
    831c5043daf4032bcdc27858aac21aba06d9b77e.`

## Assets (final, from 831c504)

Downloaded from
`https://github.com/Ron-warrior/halcora/releases/download/prealpha/` and
verified with `sha256sum -c SHA256SUMS` (both `OK`):

| File | Bytes | SHA-256 |
|---|---|---|
| `halcora-full-2026.12.30-x86_64.iso` | 1,992,196,096 | `d3193b726fb078ea53a94bbe1ba610a6ed86297d8714eaab4dc081dc1c6bc2b5` |
| `halcora-lite-2026.12.30-x86_64.iso` | 1,549,041,664 | `7002a89f0f1fffb8c535ee1bcddb92ce4b53e7d014b57da8ae24a99763155448` |
| `SHA256SUMS` | 202 | `8ef724dbee19aca6def9d0ace1a7e54bca1f88acbee8ec94a8a9a962998a6bb2` |
| `Halcora.exe` (unchanged) | 65,877,761 | `2817443f9bca8fe96276b9fc07e71bbef87c589ca0c0dd244c36dc2129533623` |

Both ISO sizes are the same as the previous `e4c51f7` build; the hashes differ.

## Host / QEMU / firmware

- Ubuntu 24.04 container, 4 vCPUs, 7.8 GiB RAM, no root. QEMU 8.2.2
  (`1:8.2.2+ds-0ubuntu1.20`) extracted locally from Ubuntu debs; KVM
  (`-machine q35 -accel kvm -cpu host -m 4096 -smp 2 -vga std -display none
  -nic none`), headless, HMP monitor Unix socket, raw `screendump` framebuffer
  captures at 1280x800 converted PPM→PNG with ffmpeg.
- BIOS: blank disk `-drive file=<disk>,if=virtio,format=qcow2`, live with
  `-cdrom <iso> -boot d -no-reboot`, installed with `-boot c` and no CD-ROM.
- UEFI: OVMF 4 MB firmware from Ubuntu edk2 `2024.02-2ubuntu0.10`:
  `OVMF_CODE_4M.fd` read-only pflash and a **fresh copy of `OVMF_VARS_4M.fd`**
  for every boot; live with `-cdrom <iso> -boot order=d,menu=on`, installed with
  `-boot order=c` and no CD-ROM.
- Keyboard input through `hmp.py` (QEMU `sendkey`). A runner restart stopped the
  first BIOS attempt on the final ISO before the installer started; it was
  restarted from a fresh disk.

## Result 1 — full ISO on BIOS (831c504)

- Timeline (UTC): live VM launched 09:55:14; first-run desktop screenshot
  09:57:17 (~123 s); Windows 09:57:38; No to MiSans 09:57:46; **Install
  Halcora** opened 09:58:09; six answers with screenshots; final password
  09:58:48; `Halcora is installed on /dev/vda.` captured 10:00:12.
- Installed disk booted alone 10:00:33: GRUB `Booting 'Halcora Linux'`
  (10:00:44 capture), SDDM **Halcora Tester** 10:01:20; password at 10:01:38;
  installed desktop; Konsole checks 10:02–10:05.
- Installer output: GPT not used (BIOS MBR single bootable partition),
  `unsquashfs` copied 211,350 files, `Initcpio image generation successful`,
  `Installing for i386-pc platform. Installation finished. No error reported.`,
  `Found linux image: /boot/vmlinuz-linux`, `Found initrd image:
  /boot/initramfs-linux.img`, `Halcora is installed on /dev/vda.`
- `systemctl --failed`:
  ```
    UNIT LOAD ACTIVE SUB DESCRIPTION

  0 loaded units listed.
  ```
  `failed count: 0`; `preset lines: 0` (journal has no `Applying preset
  policy.`); machine-id `b8cde68ad2694687ae832ccbf3a951d7`; `masked` for
  `systemd-networkd.service`, `systemd-networkd-wait-online.service`,
  `systemd-networkd.socket`.
- `journalctl -b -p err` showed only:
  `Dec 30 10:01:47 halcora kernel: virt/tdx: TDX not supported by the host
  platform` (KVM host message).
- Wants: `/etc/systemd/system/multi-user.target.wants` has ModemManager,
  NetworkManager, remote-fs, sshd, systemd-resolved; `network-online.target.wants`
  has NetworkManager-wait-online; `/etc/systemd/system/systemd-networkd*` are
  symlinks to `/dev/null`.
- Desktop/theme: `NAME="Halcora"`, `ID=halcora`, `IMAGE_ID=halcora-full`,
  `IMAGE_VERSION=2026.12.30`; `widgetStyle=kvantum`;
  `ColorScheme=HalcoraHyperOSLight`; Plasma theme `HalcoraHyperOS`;
  `Image=file:///usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`;
  `SlidePaths=/usr/share/plasma/wallpapers,/usr/share/wallpapers`;
  `~/.config/halcora/first-run-done` owned by `tester`, mtime 09:56:32 UTC
  (live-session time).
- Leftovers: `getent passwd live` prints nothing; `/home` holds only `tester`
  (`.config` has kdeglobals, plasmarc, plasma-org.kde.plasma.desktop-appletsrc,
  halcora and more); `/etc/sysusers.d` and `/etc/polkit-1/rules.d` empty; no
  `/etc/systemd/system/sddm.service.d`; `/etc/sddm.conf.d/10-halcora.conf`
  contains only `[General] NumLock=on` and `[Theme] Current=breeze`; root
  `root:x:0:0:root:/root:/usr/bin/bash`; `id -Gn` → `tester network video
  storage audio wheel`; `/boot` has `grub`, `initramfs-linux.img`,
  `vmlinuz-linux`; `bootctl status` says not booted with EFI (expected on BIOS).

## Result 2 — full ISO on UEFI/OVMF (831c504)

- Timeline (UTC): live VM launched 10:06:08; systemd-boot menu (default,
  `(NVIDIA)`, two speech entries, reboot firmware; 15 s countdown) captured
  10:06:18; live first-run desktop 10:08:20; Windows 10:08:39; No to MiSans
  10:08:46; Install Halcora selected and opened; final password 10:09:51;
  copying screenshot 10:09:53; progress 27% at 10:11:17; complete at 10:12:50
  (unsquashfs in this UEFI run took about two minutes; the other runs took about
  one).
- Installer output: GPT `label: gpt`, `/dev/vda1` 512M EFI System, `/dev/vda2`
  19.5G Linux root, `mkfs.fat` succeeded, `unsquashfs` copied 433,233 blocks
  (211,350 files), `Initcpio image generation successful`, `Installing the
  bootloader (uefi)`, `Installing for x86_64-efi platform.`,
  `Installation finished. No error reported.`, `Found linux image:
  /boot/vmlinuz-linux`, `Found initrd image: /boot/initramfs-linux.img`,
  `Warning: os-prober will not be executed to detect other bootable partitions.`,
  `Adding boot menu entry for UEFI Firmware Settings ...`, `Adding boot menu
  entry for EFI BootNext: ...` lines, `Halcora is installed on /dev/vda.`
- Installed disk booted alone with fresh OVMF vars, no ISO, at 10:13:08: GRUB
  menu `Halcora Linux` (also UEFI Firmware Settings) captured 10:13:20; SDDM
  **Halcora Tester** 10:14:01; password at 10:14:20; installed UEFI desktop
  reached (clean desktop captured after closing Konsole/Dolphin); checks
  10:15–10:19.
- `systemctl --failed`: `0 loaded units listed.`; `failed count: 0`; `preset
  lines: 0`; machine-id `e263333ecd5e470b9a29ce754cbf652c`; three `masked`.
- EFI/filesystem: `/sys/firmware/efi` exists; `bootctl status` shows
  `systemd-boot not installed in ESP.` and firmware n/a (GRUB boot), no
  error-level firmware messages; `lsblk` shows `vda1 vfat 512M /boot/efi`,
  `vda2 ext4 19.5G /`; `/etc/fstab` has the vfat ESP by UUID at `/boot/efi`
  (`UUID=86E8-8BC0`, vfat, rw,relatime,fmask=0022,dmask=0022,codepage=437,
  iocharset=ascii,shortname=mixed,utf8,errors=remount-ro) and ext4 root
  (`UUID=dfb6bb71-d14a-4476-b702-cc73b6a6b480`); `/boot/efi/EFI/BOOT/BOOTX64.EFI`
  exists (`-rwxr-xr-x 1 root root 167936` bytes in the listing); `efibootmgr`
  lists `Boot0000 UiApp`, `Boot0001 UEFI Misc Device` (BootCurrent 0001,
  BootOrder 0000,0001,0002) and `Boot0002 EFI Internal Shell`, and no `Halcora`
  entry — `grub-install --removable` uses the fallback path and adds no NVRAM
  entry.
- `journalctl -b -p err` showed only the TDX line. Wants same as BIOS (no
  networkd wants; networkd trio symlinked to `/dev/null`).
- Desktop/theme: same checks as BIOS pass, including `IMAGE_ID=halcora-full`,
  kvantum, `HalcoraHyperOSLight`, `HalcoraHyperOS`, Halcora wallpaper path;
  `first-run-done` mtime 10:07:28 UTC (live-session time). No first-run dialog
  on the installed desktop.
- Leftovers: `live: none`; `/home` only `tester`; `/etc/sysusers.d` empty; no
  `sddm.service.d`; `10-halcora.conf` numlock + Breeze; root shell
  `/usr/bin/bash`; groups tester network video storage audio wheel; `/boot` has
  `efi grub initramfs-linux.img vmlinuz-linux`; `/etc/polkit-1/rules.d` empty
  under `sudo`.

## Result 3 — lite ISO on UEFI/OVMF (831c504)

- Timeline (UTC): live VM launched 10:20:28; boot menu captured 10:20:38; live
  first-run desktop 10:22:36; Windows 10:22:50; No to MiSans 10:22:57; Install
  Halcora selected/opened; answers `vda`, `vda`, `Halcora Tester`, `tester`,
  `halcora2026`, `halcora2026`; final password 10:24:01; `unsquashfs` finished
  171,826 files and mkinitcpio hooks were running at 10:25:20; complete at
  10:25:59 (`Initcpio image generation successful`, `Installing for x86_64-efi
  platform. Installation finished. No error reported.`, `Found linux image:
  /boot/vmlinuz-linux`, `Found initrd image: /boot/initramfs-linux.img`,
  `Halcora is installed on /dev/vda.`).
- Installed disk booted alone with fresh OVMF vars, no ISO, at 10:26:16: GRUB
  menu captured 10:26:28; SDDM **Halcora Tester** 10:27:10; password at 10:27:30;
  installed lite desktop, checks until 10:29:35.
- `systemctl --failed`: `0 loaded units listed.`; `failed count: 0`; `preset
  lines: 0`; machine-id `7210af6f25de43a0b28b3ac29ff667f4`; three `masked`.
- `NAME="Halcora"`, `ID=halcora`, `IMAGE_ID=halcora-lite`,
  `IMAGE_VERSION=2026.12.30`; `widgetStyle=kvantum`;
  `ColorScheme=HalcoraHyperOSLight`; Plasma theme `HalcoraHyperOS`;
  `Image=file:///usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`;
  `SlidePaths=/usr/share/plasma/wallpapers,/usr/share/wallpapers`;
  `live: none`; `/etc/sysusers.d` empty; `/etc/sddm.conf.d/10-halcora.conf`
  present; `/boot/efi/EFI/BOOT/BOOTX64.EFI` present.
- Installed lite desktop shows the Halcora wallpaper and the Windows-style
  taskbar; no first-run dialog.

## What still does not work / is not tested

- **No failed unit remains** on any of the three installed systems. If
  `systemctl --failed` is run on the installed desktop it prints `0 loaded units
  listed.` (empty table, no unit rows).
- **No named UEFI NVRAM boot entry.** `grub-install --target=x86_64-efi
  --efi-directory=/boot/efi --bootloader-id=Halcora --removable` installs
  `/boot/efi/EFI/BOOT/BOOTX64.EFI` and adds no `Halcora` entry to `efibootmgr`;
  OVMF booted the fallback path. Firmware that requires a named NVRAM entry was
  not tested. Follow-up: when `/sys/firmware/efi/efivars` is writable, run a
  second `grub-install` without `--removable` (or `efibootmgr --create`) to add
  the entry, keeping the removable copy as fallback.
- **Real hardware, Secure Boot, NVIDIA/`chwd`:** all boots used QEMU/KVM with
  Secure Boot off and no NVIDIA driver; untested on hardware.
- **Network with a real link, Wi-Fi and sound:** VM had `-nic none` and no audio
  device; untested. NetworkManager is enabled; networkd units are masked.
- **macOS layout:** not applied or tested.
- **Lite on BIOS/syslinux:** not tested (lite was tested on UEFI only).
- **`copytoram` path and the live-disk guard in the installer:** not exercised
  by `-cdrom` runs.
- **Discover listing, wallpaper picker metadata, manual Welcome Center
  launch:** untested.
- **`Halcora.exe`, `halcora-migrate` on NTFS, `install-existing-plasma.sh`:**
  untested / never run.
- **Install-alongside:** not supported; disk is erased.
- **Non-fatal installer messages:** `sd-vconsole: "/etc/vconsole.conf" not
  found, will use default values`; `os-prober will not be executed to detect
  other bootable partitions`; `Warning: os-prober is not installed; EFI
  BootNext entries will not be filtered...`; KVM host line `virt/tdx: TDX not
  supported by the host platform`.
- **Cosmetic:** installed taskbar at 1280x800 shows no clock/date text;
  Plasma style recolour still partial (41 of 120 `.svgz` untouched).
- **Release body:** still says UEFI is untested because it was written by the
  ISO workflow at build time (09:42 UTC), before these UEFI runs; the evidence
  here supersedes it for UEFI.

## Temporary files

The downloaded ISOs, qcow2 test disks, extracted QEMU/OVMF tree and logs were
removed after this report; only the screenshots and these notes remain in the
tree.
