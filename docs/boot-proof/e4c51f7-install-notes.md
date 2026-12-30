# Install proof notes — commit e4c51f7

Two install runs in QEMU/KVM (BIOS/syslinux) on 2026-12-30, both started from
the **Install Halcora** launcher in a live desktop, with one blank 20 GiB qcow2
disk attached as `/dev/vda` and no other disk, no NIC and no sound device.

1. **First run, full ISO from `86c91e3` (the previously booted release):** the
   installer completed and printed success, but the installed disk stopped at
   the `grub>` prompt. `/boot` contained only `grub/` and `grub.cfg` had no
   Linux entry. Fixed in commit `e4c51f7`.
2. **Second run, full ISO from `e4c51f7` (the new release):** the installer
   completed, the disk booted through GRUB and SDDM to the installed Plasma 6
   Wayland desktop, and the Windows layout, Halcora wallpaper, Kvantum widget
   style and HyperOS colours were already in place without asking again.
   One systemd unit still fails; exact text and cause are below.

The live image itself and the installed system are the same data (the installer
unpacks the live squashfs), so the installed system also has `halcora-branding`,
the Halcora packages, the pre-seeded Welcome Center config and the `C.UTF-8`
locale.

## Assets and CI

- **Full ISO booted and installed:** `halcora-full-2026.12.30-x86_64.iso`
  - Size: **1,992,196,096 bytes** (1.86 GiB)
  - SHA-256: `4c288464a16ed4374776cd8af87a34bfc4f8fcbec917bfae5f993892f76be973`
  - Verified against the release `SHA256SUMS` with `sha256sum -c`.
- **Lite ISO published from the same commit (not booted in this round):**
  `halcora-lite-2026.12.30-x86_64.iso`
  - Size: **1,549,041,664 bytes** (1.44 GiB)
  - SHA-256: `491463fa6a296904e4e39ab4e4079f97bad06e4334a0124a0f2b35417de04f77`
- **Other release assets:** `SHA256SUMS` (202 bytes, SHA-256
  `e2157a34c56785c30c0def37ebdcdf8f8470fce86ab5a65bcf5b31be8d9f72db`);
  `Halcora.exe` is unchanged from `3657967` (65,877,761 bytes, SHA-256
  `2817443f9bca8fe96276b9fc07e71bbef87c589ca0c0dd244c36dc2129533623`).
- **Workflows for `e4c51f7`:** Check run
  [52698487987](https://github.com/Ron-warrior/halcora/actions/runs/52698487987)
  completed **success** at 06:55:41 UTC; ISO run
  [52698488064](https://github.com/Ron-warrior/halcora/actions/runs/52698488064)
  completed **success** at 07:19:40 UTC (Build full ISO job 163091896490,
  06:54:47–07:14:40 UTC; Build lite ISO job 163091896125, 06:54:48–07:17:26 UTC;
  Publish prealpha release job 163102358799, 07:17:40–07:19:40 UTC); Pages run
  [52698485899](https://github.com/Ron-warrior/halcora/actions/runs/52698485899)
  completed **success** at 06:55:38 UTC.
- **Host / QEMU:** Ubuntu 24.04 container, 4 vCPUs, 7.8 GiB RAM, no root. QEMU
  8.2.2 (`1:8.2.2+ds-0ubuntu1.20`, extracted locally from Ubuntu `.deb`
  packages), KVM, `-machine q35 -accel kvm -cpu host -m 4096 -smp 2 -vga std
  -display none -nic none`. Live boot: `-drive
  file=halcora-disk.qcow2,if=virtio,format=qcow2 -cdrom <iso> -boot d
  -no-reboot`. Installed boot: the same disk, `-boot c`, no CD-ROM. HMP monitor
  socket; raw QEMU `screendump` framebuffer captures at 1280x800 converted from
  PPM to PNG with ffmpeg. The blank disk was 20 GiB qcow2 (guest `/dev/vda`);
  the ISO was `/dev/sr0`.

## First install run (full ISO from 86c91e3) — installer completed, disk did not boot

- VM started 06:25:04 UTC; live desktop with the Halcora first-run dialog was
  captured at 06:27:11 UTC (~127 s, slower than the earlier ~100 s runs).
  Chose **Windows**, then **No** to MiSans.
- Opened **Install Halcora** from the Plasma launcher (Meta, typed `install`,
  Enter). It opened a Konsole window without asking for a password; the prompt
  showed the disk list (`vda 20G virtio`) and `Disk to ERASE ...`.
- **Prompts and answers (identical in both runs):**

  | Prompt | Answer |
  |---|---|
  | `Disk to ERASE (for example sda or nvme0n1):` | `vda` |
  | `Type the disk name again to confirm (vda):` | `vda` |
  | `Your name shown on the login screen:` | `Halcora Tester` |
  | `Username (lowercase letters, digits, dashes):` | `tester` |
  | `Password:` | `halcora2026` |
  | `Password again:` | `halcora2026` |

  There were no other prompts. The password characters were not echoed.
- The installer partitioned `/dev/vda` (one bootable 20G Linux partition,
  `/dev/vda1`), created ext4, unpacked `airootfs.sfs` (211,350 files, 12,154
  directories), wrote `/etc/fstab`, created user `tester`, installed GRUB for
  `i386-pc`, and printed `Halcora is installed on /dev/vda.` and `Remove the
  installation medium and restart the computer.`
- **What was wrong:** the output showed GRUB found no Linux image, and
  `grub-mkconfig` wrote only the UEFI firmware entry. Booting the disk alone
  stopped at `grub>`. At the GRUB prompt:
  - `ls` showed `(hd0) (hd0,msdos1)`.
  - `ls (hd0,msdos1)/boot` showed only `grub/`: no `vmlinuz-linux`, no
    `initramfs-linux.img`.
  - `cat (hd0,msdos1)/boot/grub/grub.cfg` showed no `menuentry` for Linux (only
    the `30_uefi-firmware` block and empty custom sections).
  - `ls (hd0,msdos1)/usr/lib/modules` showed `7.3.11-arch1-2/`, so the kernel
    modules and kernel image were on the disk; only `/boot` was empty.

### Fix in commit e4c51f7

`iso/overlay/usr/local/bin/halcora-install` now:

- copies the kernel image from `/usr/lib/modules/*/vmlinuz` to
  `/boot/vmlinuz-linux`, removes `/etc/mkinitcpio.conf.d/archiso.conf`, and runs
  `arch-chroot /mnt/halcora mkinitcpio -P` before installing GRUB; it fails if
  `/boot/initramfs-linux.img` is missing;
- copies the running live account's `/home/live/.config` into the new account's
  home before deleting `/home/live`, so the chosen layout, Kvantum style,
  HyperOS colours, wallpaper and `halcora/first-run-done` marker persist and the
  installed user is not asked again;
- changes root's shell from the missing `/usr/bin/zsh` to `/usr/bin/bash`;
- removes releng's live-only units (`pacman-init`, its tmpfs mount,
  `choose-mirror`, livecd units, `iwd`, stale networkd wants) and dangling
  wants, keeps a non-autologin SDDM drop-in with numlock and the Breeze theme,
  sets `GRUB_DISTRIBUTOR="Halcora"`, and fails if `grub.cfg` has no Linux entry;
- handles archiso's `copytoram` squashfs path (`/run/archiso/copytoram/airootfs.sfs`)
  and recovers the live medium from `/proc/cmdline` for the live-disk guard.
  This path was not exercised by the QEMU `-cdrom` run.

The commit also updated the `iso.yml` release body and `iso/README.md`; CI then
built and published the new pair from `e4c51f7`.

## Second install run (full ISO from e4c51f7) — complete

- ISO downloaded 07:22:31 UTC and verified. VM started 07:22:43 UTC; live
  desktop with the first-run dialog captured 07:24:16 UTC (~93 s). Chose
  **Windows** (`ret`), then **No** to MiSans (`right`, `ret`).
- Opened **Install Halcora** from the launcher at ~07:25:00 UTC; the installer
  window was captured at 07:25:10 UTC. Answered every prompt as in the table
  above. The final password was entered at 07:26:00 UTC; copying began in
  `halcora-2026.12.30-install-10-copying.png`.
- The installer finished at 07:27:19 UTC (~75 s after the last answer). Its
  output included:
  - `WARNING: sd-vconsole: "/etc/vconsole.conf" not found, will use default values`
    (mkinitcpio warning; image generation then reported
    `==> Initcpio image generation successful`);
  - `Installing the bootloader (bios)`, `Installing for i386-pc platform.`,
    `Installation finished. No error reported.`;
  - `Found linux image: /boot/vmlinuz-linux`,
    `Found initrd image: /boot/initramfs-linux.img`;
  - `Warning: os-prober will not be executed to detect other bootable partitions.`
    (single-OS install; GRUB_DISABLE_OS_PROBER default);
  - `Halcora is installed on /dev/vda.`
- The VM was quit; the disk was booted alone with `-boot c`. GRUB showed
  `Booting 'Halcora Linux'`, then `Loading Linux linux ...` and
  `Loading initial ramdisk ...` (captured 07:27:42 UTC). SDDM's Breeze greeter
  appeared with the user **Halcora Tester** (captured 07:28:26 UTC). The
  password was typed at 07:28:37 UTC and the installed desktop was captured at
  07:28:51 UTC.

### What the installed desktop showed

- **Layout choice kept:** directly after login the desktop showed the
  **Halcora wallpaper** (pale blue/white) and the **Windows-style light
  taskbar** with the blue four-square Start button. **No Halcora first-run
  dialog and no KDE Welcome Center** appeared.
- `~/.config/halcora/first-run-done` exists with owner `tester` and mtime
  07:23 UTC, i.e. the timestamp from the live session before the install, which
  shows the file was copied rather than recreated.
- Konsole output on the installed system:
  - `/etc/os-release`: `NAME="Halcora"`, `PRETTY_NAME="Halcora (prealpha)"`,
    `ID=halcora`, `IMAGE_ID=halcora-full`, `IMAGE_VERSION=2026.12.30`.
  - `kreadconfig6 --file kdeglobals --group KDE --key widgetStyle` → `kvantum`.
  - `kreadconfig6 --file kdeglobals --group General --key ColorScheme` →
    `HalcoraHyperOSLight`.
  - `kreadconfig6 --file plasmarc --group Theme --key name` → `HalcoraHyperOS`.
  - `grep -E "Image=|SlidePaths=" ~/.config/plasma-org.kde.plasma.desktop-appletsrc`
    → `Image=file:///usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`
    and `SlidePaths=/usr/share/plasma/wallpapers,/usr/share/wallpapers`.
- Dolphin opened with the styled dark titlebar and light Kvantum widgets over
  the installed desktop.
- Account and boot checks:
  - `getent passwd root` → `root:x:0:0:root:/root:/usr/bin/bash`.
  - `id tester` → `uid=1000(tester) gid=1000(tester)
    groups=1000(tester),90(network),998(wheel),995(audio),985(storage),983(video)`.
  - `/boot` contains `grub/`, `initramfs-linux.img` (15,732,476 bytes) and
    `vmlinuz-linux` (17,494,528 bytes).
  - `systemctl is-enabled pacman-init.service` → `not-found`;
    `iwd.service` → `disabled`; `sddm.service` → `enabled`.
  - `echo halcora2026 | sudo -S -p "" id -u` → `0` (sudo works; the usual
    first-use lecture was printed).
  - `locale` → `LANG=C.UTF-8`, `LC_CTYPE="C.UTF-8"`, `LC_NUMERIC="C.UTF-8"`.
  - Leftover checks (captures
    `halcora-2026.12.30-install-21-live-leftovers.png` and `-22-sddm-dropin.png`):
    `getent passwd live` prints nothing; `/home` holds only `tester` (with the
    copied `.config`); `/etc/sysusers.d` and `/etc/polkit-1/rules.d` are empty;
    there is no `/etc/systemd/system/sddm.service.d`; `/etc/sddm.conf.d` holds
    `10-halcora.conf` with only `[General] NumLock=on` and `[Theme]
    Current=breeze`; `systemctl is-enabled sddm` → `enabled`.

## What still does not work

### `systemd-networkd-wait-online.service` fails on the installed system

`systemctl --failed` on the installed desktop lists one unit:

```
  UNIT                             LOAD   ACTIVE SUB    DESCRIPTION
● systemd-networkd-wait-online.service loaded failed failed Wait for Network to be Online
```

`journalctl -b -p err --no-pager` shows the exact error text:

```
Dec 30 07:30:46 halcora systemd-networkd-wait-online[851]: Timeout occurred while waiting for network connectivity.
Dec 30 07:30:46 halcora systemd[1]: Failed to start Wait for Network to be Online.
```

The same journal also contains the kernel message
`Dec 30 07:27:47 halcora kernel: virt/tdx: TDX not supported by the host platform`
(an error-level KVM host message, not a Halcora failure).

**Cause:** the installer removes `/etc/machine-id` so the installed machine gets
a fresh identity. With no machine-id, systemd treats the first installed boot as
a first boot and applies its preset policy (journal at 07:27:51: `Applying preset
policy.`). The preset re-created the enablement symlinks at 07:27:50–51,
including
`/etc/systemd/system/multi-user.target.wants/systemd-networkd.service` and
`/etc/systemd/system/network-online.target.wants/systemd-networkd-wait-online.service`
(the installer had removed them and build.sh had pointed the first at
`/dev/null`). systemd-networkd then ran with no `.network` files and the
wait-online unit timed out because the VM has no NIC (`-nic none`). The desktop
is unaffected, but the unit failure is real. **Not fixed in e4c51f7.** The
minimal fix is to generate `/etc/machine-id` in the target during install
(`arch-chroot "$TARGET" systemd-machine-id-setup`) and/or mask
`systemd-networkd.service` and `systemd-networkd-wait-online.service`; it needs
a new ISO and another boot to prove.

### Not tested or still open

- **UEFI/OVMF install and boot:** not run; this proof is BIOS/syslinux only.
  The UEFI code path in the installer was not exercised.
- **Network:** the VM had `-nic none`. NetworkManager, Wi-Fi, and the failed
  networkd unit with a real link are untested.
- **Sound:** no audio device in the VM; untested.
- **Real hardware, NVIDIA/`chwd`, Secure Boot signing:** untested.
- **macOS layout:** not chosen or tested; only the Windows layout was exercised.
- **`halcora-install` `copytoram` path and the live-disk guard:** code added,
  not exercised by the `-cdrom` run.
- **Lite ISO from e4c51f7:** built and published but not booted; the earlier
  lite boot was from `86c91e3`.
- **Discover listing, wallpaper picker metadata, manual Welcome Center
  launch:** not tested.
- **Cosmetic:** the Windows-style taskbar in the 1280x800 captures shows no
  clock/date text (same in the live captures before installation).
- **Theme completeness:** the Plasma style recolour remains partial (41 of 120
  `.svgz` untouched); the screenshots show the HyperOS light shell, not a
  pixel-level audit.
- **Windows launcher / migration / existing Plasma:** `Halcora.exe` was not
  double-clicked, `halcora-migrate` did not run on NTFS, and
  `packages/install-existing-plasma.sh` did not run.
- **Install-alongside:** not supported; the installer erases the named disk.

## Temporary files

The downloaded ISO, the QEMU disk image, the extracted QEMU tree and logs were
removed after this report; only the screenshots and these notes remain in the
tree.
