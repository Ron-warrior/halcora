# Install and boot proof: 2026-12-30 full ISO (commit e4c51f7)

On 2026-12-30 the 2026.12.30 full image built from commit
`e4c51f71607d588f31137fd1a50be70dd37308f9` was installed from its live desktop
in QEMU/KVM (BIOS/syslinux) onto a blank 20 GiB virtio disk and rebooted. The
installed disk booted through GRUB and SDDM to the **installed Plasma 6 Wayland
desktop**, with **Halcora branding, Kvantum widgets, HyperOS-light colours, the
Halcora wallpaper and the Windows layout chosen in the live session** already
in place. The installer was run from **Install Halcora** as a normal live user,
with no password prompt.

This was the second install run. The **first run, on the previous full ISO from
`86c91e3`, completed but produced an unbootable disk** that stopped at `grub>`.
Commit `e4c51f7` fixed the installer; CI built the new pair, and the second run
used that ISO.

- **Workflows on `e4c51f7`:** Check run
  [52698487987](https://github.com/Ron-warrior/halcora/actions/runs/52698487987)
  **success** (06:55:41 UTC); ISO run
  [52698488064](https://github.com/Ron-warrior/halcora/actions/runs/52698488064)
  **success** (07:19:40 UTC, Build full ISO, Build lite ISO and Publish prealpha
  release jobs all success); Pages run
  [52698485899](https://github.com/Ron-warrior/halcora/actions/runs/52698485899)
  **success** (06:55:38 UTC) before this docs commit.
- **Full image booted and installed:** `halcora-full-2026.12.30-x86_64.iso`
  - Size: **1,992,196,096 bytes** (1.86 GiB)
  - SHA-256: `4c288464a16ed4374776cd8af87a34bfc4f8fcbec917bfae5f993892f76be973`
  - Verified against the release `SHA256SUMS` (`sha256sum -c` → `OK`).
- **Lite image published from `e4c51f7` (not booted this round):**
  `halcora-lite-2026.12.30-x86_64.iso`, 1,549,041,664 bytes, SHA-256
  `491463fa6a296904e4e39ab4e4079f97bad06e4334a0124a0f2b35417de04f77`.
- **Other release assets:** `SHA256SUMS` (202 bytes, SHA-256
  `e2157a34c56785c30c0def37ebdcdf8f8470fce86ab5a65bcf5b31be8d9f72db`);
  `Halcora.exe` unchanged from `3657967` (65,877,761 bytes, SHA-256
  `2817443f9bca8fe96276b9fc07e71bbef87c589ca0c0dd244c36dc2129533623`).
- **Host / QEMU:** Ubuntu 24.04 container, 4 vCPUs, 7.8 GiB RAM, no root. QEMU
  8.2.2 (Ubuntu `.deb` packages extracted locally), KVM,
  `-machine q35 -accel kvm -cpu host -m 4096 -smp 2 -vga std -display none
  -nic none`; live boot with `-drive file=halcora-disk.qcow2,if=virtio,format=qcow2
  -cdrom <iso> -boot d -no-reboot`; installed boot with the same disk and
  `-boot c`, no CD-ROM. HMP `screendump` framebuffer captures at 1280x800,
  converted from PPM to PNG. No NIC, no sound, no disk other than the blank
  20 GiB qcow2 (guest `/dev/vda`; ISO as `/dev/sr0`).
- **Detailed notes:** [e4c51f7-install-notes.md](e4c51f7-install-notes.md).

## First run on the previous ISO (`86c91e3`) — failed after "success"

The live desktop appeared at 06:27:11 UTC, then **Install Halcora** was opened
from the launcher and given the same prompts and answers as below. The
installer printed
`Halcora is installed on /dev/vda.`, but `grub-mkconfig` found no Linux image.
Booting the disk alone at 06:32 UTC stopped at `grub>`: `ls
(hd0,msdos1)/boot` showed only `grub/`, and `grub.cfg` had no Linux entry.

1. [halcora-2026.12.30-install-fail-01-disk-prompt.png](halcora-2026.12.30-install-fail-01-disk-prompt.png)
   — the live desktop with the installer's Konsole window asking for a disk.
2. [halcora-2026.12.30-install-fail-02-complete.png](halcora-2026.12.30-install-fail-02-complete.png)
   — installer output ending in `Halcora is installed on /dev/vda.`; no
   `Found linux image` line appears.
3. [halcora-2026.12.30-install-fail-03-grub-prompt.png](halcora-2026.12.30-install-fail-03-grub-prompt.png)
   — the installed disk booting to the GRUB 2.2.16 `grub>` prompt.
4. [halcora-2026.12.30-install-fail-04-grub-boot-empty.png](halcora-2026.12.30-install-fail-04-grub-boot-empty.png)
   — `ls (hd0,msdos1)/boot` shows only `grub/`.
5. [halcora-2026.12.30-install-fail-05-grub-cfg.png](halcora-2026.12.30-install-fail-05-grub-cfg.png)
   — `grub.cfg` has no Linux `menuentry` (only the UEFI firmware section and
   empty custom sections).

**Fix in `e4c51f7`:** the installer copies the kernel to `/boot/vmlinuz-linux`,
removes the archiso mkinitcpio drop-in, runs `mkinitcpio -P`, copies the live
account's `~/.config` to the new account (layout, wallpaper, Kvantum and the
first-run marker), fixes root's missing shell, removes releng's live-only
units, keeps a non-autologin SDDM drop-in, adds a `copytoram` squashfs fallback,
and fails if `grub.cfg` has no Linux entry.

## Second run on the fixed ISO (`e4c51f7`) — completed

VM started 07:22:43 UTC; live desktop with the first-run dialog at 07:24:16 UTC
(~93 s). **Install Halcora** was opened from the launcher at about 07:25:00 UTC
and its window was captured at 07:25:10 UTC; the last password was entered at
07:26:00 UTC and the installer finished at 07:27:19 UTC. The disk booted alone
at 07:27:35 UTC, SDDM appeared at 07:28:26 UTC, and the installed
desktop was captured at 07:28:51 UTC.

**Every prompt and answer (both runs):**

| Prompt | Answer |
|---|---|
| `Disk to ERASE (for example sda or nvme0n1):` | `vda` |
| `Type the disk name again to confirm (vda):` | `vda` |
| `Your name shown on the login screen:` | `Halcora Tester` |
| `Username (lowercase letters, digits, dashes):` | `tester` |
| `Password:` | `halcora2026` |
| `Password again:` | `halcora2026` |

No other prompts appeared; password characters were not echoed. The installer
partitioned `/dev/vda` (one bootable 20G Linux partition `/dev/vda1`), made
ext4, unpacked `airootfs.sfs` (211,350 files), wrote `/etc/fstab`, created
`tester`, built the initramfs (`Initcpio image generation successful`), installed
GRUB for `i386-pc`, and wrote `grub.cfg` with `Found linux image:
/boot/vmlinuz-linux` and `Found initrd image: /boot/initramfs-linux.img`.

6. [halcora-2026.12.30-install-01-first-run.png](halcora-2026.12.30-install-01-first-run.png)
   — live first-run dialog, no KDE Welcome Center covering it.
7. [halcora-2026.12.30-install-02-misans.png](halcora-2026.12.30-install-02-misans.png)
   — MiSans question after choosing **Windows**; chose **No**.
8. [halcora-2026.12.30-install-03-windows-live.png](halcora-2026.12.30-install-03-windows-live.png)
   — live Windows-style desktop with the Halcora wallpaper.
9. [halcora-2026.12.30-install-04-disk-prompt.png](halcora-2026.12.30-install-04-disk-prompt.png)
   — **Install Halcora** window: disk list (`vda 20G virtio`) and disk prompt.
10. [halcora-2026.12.30-install-05-confirm-disk.png](halcora-2026.12.30-install-05-confirm-disk.png)
    — confirmation prompt after answering `vda`.
11. [halcora-2026.12.30-install-06-name-prompt.png](halcora-2026.12.30-install-06-name-prompt.png)
    — name prompt; `Halcora Tester` was entered.
12. [halcora-2026.12.30-install-07-username-prompt.png](halcora-2026.12.30-install-07-username-prompt.png)
    — username prompt; `tester` was entered.
13. [halcora-2026.12.30-install-08-password-prompt.png](halcora-2026.12.30-install-08-password-prompt.png)
    — first password prompt (input hidden).
14. [halcora-2026.12.30-install-09-password-again.png](halcora-2026.12.30-install-09-password-again.png)
    — password confirmation prompt (input hidden).
15. [halcora-2026.12.30-install-10-copying.png](halcora-2026.12.30-install-10-copying.png)
    — partitioning and `unsquashfs` copying the live system.
16. [halcora-2026.12.30-install-11-install-complete.png](halcora-2026.12.30-install-11-install-complete.png)
    — initramfs built, GRUB installed, `Found linux image` / `Found initrd
    image`, `Halcora is installed on /dev/vda.`
17. [halcora-2026.12.30-install-12-grub.png](halcora-2026.12.30-install-12-grub.png)
    — the installed disk's GRUB: `Booting 'Halcora Linux'`, loading the kernel
    and initial ramdisk.
18. [halcora-2026.12.30-install-13-sddm.png](halcora-2026.12.30-install-13-sddm.png)
    — installed system's SDDM login screen showing **Halcora Tester** (no
    autologin).
19. [halcora-2026.12.30-install-14-installed-desktop.png](halcora-2026.12.30-install-14-installed-desktop.png)
    — **installed desktop right after login:** Halcora wallpaper and the
    Windows-style light taskbar with the blue four-square Start button, **no
    first-run dialog and no Welcome Center**. The live layout choice was kept.
20. [halcora-2026.12.30-install-15-installed-config.png](halcora-2026.12.30-install-15-installed-config.png)
    — installed Konsole: `NAME="Halcora"`, `IMAGE_ID=halcora-full`,
    `IMAGE_VERSION=2026.12.30`; `widgetStyle=kvantum`;
    `ColorScheme=HalcoraHyperOSLight`; Plasma style `HalcoraHyperOS`;
    `Image=file:///usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`;
    `first-run-done` owned by `tester`, mtime 07:23 UTC (from the live session).
21. [halcora-2026.12.30-install-16-installed-system.png](halcora-2026.12.30-install-16-installed-system.png)
    — `id tester` (network, wheel, audio, storage, video), `/boot` containing
    `vmlinuz-linux` and `initramfs-linux.img`, `pacman-init.service`
    `not-found`, `iwd.service` disabled, `sddm.service` enabled, `sudo id -u` →
    `0`, and `locale` → `C.UTF-8`.
22. [halcora-2026.12.30-install-17-installed-errors.png](halcora-2026.12.30-install-17-installed-errors.png)
    — `root:x:0:0:root:/root:/usr/bin/bash`, `systemctl --failed` showing
    `systemd-networkd-wait-online.service` failed, and the exact journal errors.
23. [halcora-2026.12.30-install-18-installed-preset.png](halcora-2026.12.30-install-18-installed-preset.png)
    — first-boot journal showing `Applying preset policy.` re-creating the
    systemd-networkd symlinks at 07:27:51 UTC.
24. [halcora-2026.12.30-install-19-installed-dolphin.png](halcora-2026.12.30-install-19-installed-dolphin.png)
    — Dolphin on the installed desktop: dark titlebar and light Qt/Kvantum-styled
    window over the Halcora wallpaper.
25. [halcora-2026.12.30-install-20-installed-waitonline.png](halcora-2026.12.30-install-20-installed-waitonline.png)
    — the re-enabled networkd wants symlinks and the enabled network units.
26. [halcora-2026.12.30-install-21-live-leftovers.png](halcora-2026.12.30-install-21-live-leftovers.png)
    — installed Konsole as `tester`: `getent passwd live` prints nothing,
    `/home` holds only `tester` (with the copied `.config`), `/etc/sysusers.d`
    is empty, `/etc/sddm.conf.d` holds `10-halcora.conf`, and `systemctl
    --failed` still shows only `systemd-networkd-wait-online.service`.
27. [halcora-2026.12.30-install-22-sddm-dropin.png](halcora-2026.12.30-install-22-sddm-dropin.png)
    — with `sudo`: `/etc/polkit-1/rules.d` and `/etc/sysusers.d` are empty, there
    is no `/etc/systemd/system/sddm.service.d`, `10-halcora.conf` contains only
    `[General] NumLock=on` and `[Theme] Current=breeze` (no autologin), and
    `sddm` is `enabled`.

## Proven

- The full 2026.12.30 ISO built from `e4c51f7` installs from the live desktop
  through **Install Halcora** on a blank BIOS disk and reboots from that disk.
- The installed system boots via GRUB (`Booting 'Halcora Linux'`) and SDDM to
  the installed Plasma 6 Wayland desktop; login uses the password given to the
  installer. The desktop is reached about 14 s after login.
- **Layout choice kept:** the Windows-style layout and Halcora wallpaper chosen
  in the live session appear directly after installed login, with no Halcora
  first-run dialog and no KDE Welcome Center. The copied `first-run-done` file
  keeps its live-session timestamp.
- **Branding, Kvantum and HyperOS colours on the installed system:**
  `NAME="Halcora"`, `IMAGE_ID=halcora-full`, `IMAGE_VERSION=2026.12.30`,
  `widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight`, Plasma style
  `HalcoraHyperOS`, wallpaper path
  `/usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`; Dolphin is
  Qt/Kvantum styled.
- **Installed system basics:** `/boot/vmlinuz-linux` and
  `/boot/initramfs-linux.img` exist; root's shell is `/usr/bin/bash`; `tester`
  is in wheel, video, audio, storage and network; `sudo` works with the user's
  password; the `live` account, live sysusers file, live polkit rule and live
  SDDM autologin drop-in are gone (`getent passwd live` prints nothing; `/home`
  holds only `tester`; `/etc/sysusers.d` and `/etc/polkit-1/rules.d` are empty;
  `/etc/sddm.conf.d/10-halcora.conf` sets only `NumLock=on` and
  `Theme Current=breeze`); `pacman-init.service` is gone; `iwd.service` is
  disabled; SDDM is enabled with no autologin; locale is `C.UTF-8`.
- The previously booted `86c91e3` image's install failure was real and is fixed
  by `e4c51f7`: its `/boot` had no kernel or initramfs and `grub.cfg` had no
  Linux entry.

## Still broken / not proven

- **One failed unit on the installed system:**
  `systemd-networkd-wait-online.service` is `loaded failed failed` ("Wait for
  Network to be Online"). Exact journal text:
  ```
  Dec 30 07:30:46 halcora systemd-networkd-wait-online[851]: Timeout occurred while waiting for network connectivity.
  Dec 30 07:30:46 halcora systemd[1]: Failed to start Wait for Network to be Online.
  ```
  Cause: `/etc/machine-id` is removed by the installer, so systemd's first boot
  applies its preset policy and re-enables `systemd-networkd` and its
  wait-online unit (journal: `Applying preset policy.` at 07:27:51). The VM has
  no NIC (`-nic none`), so wait-online times out. The desktop is not affected.
  **Not fixed yet**; generating the machine-id during install and/or masking
  networkd needs a new ISO and another boot.
- **Kernel error-level message:** `virt/tdx: TDX not supported by the host
  platform` (KVM host message, not a Halcora failure).
- **Non-fatal installer warnings:** `sd-vconsole: "/etc/vconsole.conf" not
  found, will use default values`; `os-prober will not be executed to detect
  other bootable partitions` (single-OS install).
- **UEFI/OVMF install and boot:** not tested (BIOS/syslinux only).
- **Network and real hardware:** no NIC and no sound device in the VM; Wi-Fi,
  NetworkManager and the networkd failure with a real link are untested; real
  hardware, NVIDIA/`chwd` and Secure Boot signing are untested.
- **macOS layout:** not applied or tested.
- **`copytoram` and the live-disk guard:** code added in `e4c51f7`, not
  exercised by the `-cdrom` run.
- **Lite ISO from `e4c51f7`:** built but not booted (the previous lite boot was
  from `86c91e3`).
- **Discover listing, wallpaper picker metadata, manual Welcome Center
  launch:** untested.
- **Cosmetic:** no clock/date text is visible in the Windows-style taskbar in
  these 1280x800 captures (the same was true in the earlier live captures).
- **Theme completeness:** the Plasma style recolour is still partial (41 of 120
  `.svgz` untouched); Kvantum SVG shapes remain Fluent's; the screenshots show
  the HyperOS-light shell, not a pixel-level audit.
- **Windows launcher / migration / existing Plasma:** `Halcora.exe` was not
  double-clicked, `halcora-migrate` did not run on NTFS, and
  `packages/install-existing-plasma.sh` did not run.
- **Install-alongside:** not supported; the installer erases the named disk.

## Reproduction

Download and verify the release assets:

    curl -LO https://github.com/Ron-warrior/halcora/releases/download/prealpha/halcora-full-2026.12.30-x86_64.iso
    curl -LO https://github.com/Ron-warrior/halcora/releases/download/prealpha/SHA256SUMS
    sha256sum -c SHA256SUMS --ignore-missing

Create a blank disk and start the live VM with it attached:

    qemu-img create -f qcow2 halcora-disk.qcow2 20G
    qemu-system-x86_64 \
      -machine q35 -accel kvm -cpu host \
      -m 4096 -smp 2 -vga std -display none -nic none \
      -drive file=halcora-disk.qcow2,if=virtio,format=qcow2 \
      -cdrom halcora-full-2026.12.30-x86_64.iso -boot d -no-reboot \
      -monitor unix:/tmp/halcora-monitor.sock,server,nowait \
      -serial file:/tmp/halcora-serial.log

The first-run dialog is answered with HMP `sendkey`: `ret` chooses Windows,
`right` then `ret` chooses No to MiSans. Open the launcher with `meta_l`, type
`install`, press `ret`. The installer's prompts and answers are in the table
above (`vda`, `vda`, `Halcora Tester`, `tester`, `halcora2026` twice). When it
finishes, quit QEMU, then boot the same disk with `-boot c` and no `-cdrom`;
log in at SDDM with `tester` / `halcora2026`.

## Earlier boots (history)

- **Live boot of `86c91e3` (full and lite, 2026-12-30):**
  [86c91e3-boot-notes.md](86c91e3-boot-notes.md) and the
  `halcora-2026.12.30-final-*.png` captures. That image was the one used for the
  failed first install run above.
- **Second boot (`f3e282a`, full, pre-fix):**
  [f3e282a-boot-notes.md](f3e282a-boot-notes.md) and the
  `halcora-2026.12.30-rebuild-*.png` captures.
- **First boot (`3657967`, full, pre-fix):** the
  `halcora-2026.12.30-01..05-*.png` captures.
