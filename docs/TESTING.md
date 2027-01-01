# Testing

**For a human, or an agent with a QEMU/KVM VM.** Record what you actually see;
do not guess. Every QEMU boot in the 2026-12-30 fix round used os-kit
(https://github.com/Ron-warrior/os-kit), `bin/qemu-boot.py`, for the ISO boot,
the serial log and the PNG screendump. On 2026-12-30 the 2026.12.30 images
built from `a44e8ef` booted live in QEMU/KVM: the full ISO on **BIOS** and
**UEFI/OVMF**, the lite ISO on **BIOS**. Both layouts were applied with
`halcora-layout`, the Plasma style recolour was shown at 1280x800 and
1920x1080, and the taskbar clock showed at 1280x800. The full ISO installed on
UEFI/OVMF and created a named `Halcora` NVRAM entry. Earlier, the images built
from `831c504` installed on BIOS and UEFI/OVMF (full) and UEFI/OVMF (lite) and
rebooted with `systemctl --failed` printing `0 loaded units listed.` The report
and raw captures are in `docs/boot-proof/`. The most useful tests now are: real
hardware (UEFI and BIOS, Secure Boot off, full or lite), network with a real
link, sound, install-alongside, Discover, `halcora-migrate` on a real NTFS
disk, `Halcora.exe` on Windows and the packages on an existing Arch Plasma
desktop.

The point of this document is to get *useful* information from each run rather
than "it didn't work".

---

## Before you start

- A machine you can afford to **erase**. The installer is erase-disk only. It
  has completed four QEMU installs (three on `831c504`: full on BIOS, full on
  UEFI, lite on UEFI; one on `a44e8ef`: full on UEFI), all with
  `systemctl --failed` clean. Do not use the machine
  holding your only copy of anything.
- A USB stick, 4 GB or more.
- The ISO: https://github.com/Ron-warrior/halcora/releases/tag/prealpha
  (use the newest date; `halcora-full` for a desktop, `halcora-lite` for a
  budget laptop).
- Optional but very useful: a phone camera.
- Note the machine's GPU, and **check whether Secure Boot is on**.

On Secure Boot: this image is not signed, so with Secure Boot enabled the
firmware will refuse to boot it at all and you will get the machine's own "no
bootable device" or "security violation" message rather than anything from
Halcora. That is not a Halcora bug and there is nothing to debug. Turn it off
in the firmware settings (often `Secure Boot`, `Security`, or `Boot`), or expect
to stop at that message. Report which of the two happened; it is genuinely
useful.

Verify the download first:

    sha256sum halcora-*.iso

The hash must match the line for that file in the `SHA256SUMS` asset on the
release page. If it does not, stop: the download is corrupt and every later
result will be a lie.

Write the ISO to the USB stick with whatever you normally use (Rufus, Etcher,
`dd`). **Rufus in "DD mode".** ISO mode writes a filesystem that will not boot
the way archiso expects.

## The boot test

Do these in order. After each, note the result — the failures are the useful part.

1. Boot the USB stick. UEFI first; if it will not, try the BIOS/legacy entry.
2. Does the boot menu appear? On UEFI there should be a default entry and a
   second one marked **(NVIDIA)**. How many entries are there, and what do they
   say? (BIOS has a single entry.)
3. Does SDDM autologin to a `live` session without asking for a password? The
   live session is **Wayland** (`Session=plasma` in the SDDM drop-in). Record
   whether a graphical session starts at all.
4. Does a dialog appear at first login, titled **Welcome to Halcora**, asking
   whether to start with the Windows-style layout or the macOS-style layout
   (buttons **Windows** and **macOS**)? Which layout did you pick? A second
   dialog should offer to open Xiaomi's MiSans page — say whether it appeared.
   On the 2026-12-30 `86c91e3` full and lite boots, KDE's stock **Welcome
   Center** did not auto-open. Record whether it appears; close it (Alt+F4) if
   it does, and report that.
5. Does the Plasma desktop appear? Expected, if the Halcora packages loaded: the
   chosen layout with the HyperOS colour scheme, icons and window decoration.
   Record what you actually see. **Stock Breeze blue with default icons** means
   the Halcora packages did not apply — that is an important bug, not taste.
   In the 2026-12-30 `86c91e3` boots, choosing Windows selected the Halcora
   wallpaper (pale blue/white) and removed the stock KDE flower; say whether you
   see the Halcora wallpaper, the stock KDE wallpaper, or a blank background.
   Check whether Qt applications use the Kvantum widget style and whether
   `cat /etc/os-release` says Halcora (it should also show `IMAGE_ID=halcora-full`
   or `halcora-lite` and `IMAGE_VERSION`).
6. Right-click the desktop → does the application launcher open?
7. Open Firefox (full image only; the lite image has no browser). Does it start,
   and does it have network?
8. Open Dolphin. Does it show `live`'s home? Open Konsole; does it start?
9. Is there sound? Open System Settings → Audio and see whether devices appear.
10. Look for an **"Install Halcora"** entry in the application launcher. Does it
    appear, and does clicking it open a Konsole window titled "Install Halcora"
    running the installer without asking for a password? (The live account has
    no password; a polkit rule lets it run only this script. If it asks for a
    password or does nothing, report that.) **Do not go past the first disk
    prompt** unless you are doing the install test.

Then reboot without installing. Booting is the test; installing is the next one.

## The install test (only after the boot test passes)

Only on a sacrificial disk.

1. Launch **Install Halcora**.
2. The installer lists the disks and asks for a disk name (for example `sda` or
   `nvme0n1`). Note every prompt and what you typed. It should refuse the disk
   the live system is running from, then ask you to type the disk name again to
   confirm.
3. It asks for your name, a username and a password (typed twice, at least 4
   characters).
4. It partitions the disk: on UEFI a 512 MiB EFI partition and one ext4 root
   partition; on BIOS a single bootable partition. Then it copies the live
   system and your live account's `~/.config`, writes `/etc/fstab`, creates
   your account, copies the kernel to `/boot/vmlinuz-linux`, builds the initramfs
   (`Initcpio image generation successful`), and installs GRUB. On the
   `831c504` full (BIOS and UEFI) and lite (UEFI) ISOs it printed `Found linux
   image: /boot/vmlinuz-linux` and `Found initrd image: /boot/initramfs-linux.img`
   before finishing.
5. It should end with `Halcora is installed on /dev/…` and tell you to remove
   the installation medium and restart. Booting the disk alone should show a
   GRUB menu entry `Halcora Linux`.
6. Does the installed system boot to a login screen of its own (no autologin),
   showing the name you gave, and log in with your password? On the `831c504`
   QEMU installs, the desktop appeared about 15–20 s after the password.
7. Does the installed desktop keep the layout, wallpaper, Kvantum style and
   HyperOS colours from the live session, with no first-run dialog? In the
   `831c504` installs (full BIOS, full UEFI, lite UEFI) it did.
8. Open Konsole and run `systemctl --failed`. On the `831c504` installs (full
   BIOS, full UEFI, lite UEFI, no NIC) it printed `0 loaded units listed.` If
   any unit is listed, paste it and the matching `journalctl -b` lines. For a
   quick check also run `systemctl is-enabled systemd-networkd.service
   systemd-networkd-wait-online.service systemd-networkd.socket` (all three
   should be `masked`), `cat /etc/machine-id` (32 hex characters), `getent
   passwd live` (should print nothing) and `ls /home` (should show only your
   account).
9. If **not** bootable: is there a GRUB menu at all, or a black screen, or
   `grub>`? That distinction is the single most valuable thing in the report.
10. On UEFI, note whether the installer completes and whether the installed
    system boots, and run `efibootmgr` to see whether a named "Halcora" entry
    exists. On `831c504` under OVMF, the installer completed (`Installing for
    x86_64-efi platform. Installation finished. No error reported.`) and the
    disk booted alone through the GRUB menu entry `Halcora Linux`; `efibootmgr`
    had no named Halcora entry and OVMF used the fallback
    `\EFI\BOOT\BOOTX64.EFI`. Report what your firmware does.

## If it does not boot at all

The shape of the failure is worth more than the failure. These four are
different problems with different fixes, and telling them apart takes one
sentence:

1. **The firmware message, no boot menu.** Nothing from Halcora appears. Suspect
   Secure Boot first (above), then how the stick was written (Rufus must be in
   DD mode).
2. **The boot menu appears, then the screen goes black or the machine restarts.**
   Boot the second menu entry instead and photograph the last lines of text
   before it dies.
3. **It reaches `archiso#` or a login prompt on a black screen.** This is the
   *most informative* outcome: the live system works and the graphical session
   did not start. Photograph that screen. It means the kernel, the squashfs and
   the accounts are all fine and the problem is small.
4. **The menu appears and nothing is selectable, or the menu never times out.**
   Say so; that is the bootloader configuration, not the hardware.

If you can get a shell at any point — outcome 3 gives you one — this single
command is the most useful thing you can send back:

    journalctl -b -p err --no-pager

Copy the output, or photograph the screen. It is worth more than the rest of the
report put together.

## Report template

Copy this, fill it in, send it back verbatim. Skim-reading a vague description
costs the agent a 40-minute build cycle.

    Machine:        (CPU / GPU / RAM, Secure Boot on or off, UEFI or BIOS)
    ISO:            (full or lite, filename, SHA256SUMS matched: yes/no)
    USB tool:       (Rufus DD / Etcher / dd / …)

    Boot menu:      (appeared? entries visible? NVIDIA entry present?)
    Live session:   (autologin? which session? desktop?)
    First-run:      (dialog appeared? Welcome Center cover it? layout chosen? MiSans dialog?)
    Look:           (Windows layout / macOS layout / Breeze / broken / other; wallpaper? Kvantum? os-release?)
    Launcher:       (opens? "Install Halcora" present?)
    Network:        (yes/no — wired or wireless)
    Sound:          (yes/no)
    Firefox:        (full only — starts? has network?)
    Dolphin:        (opens? home shown?)
    Installer:      (opens in Konsole? asked for password? stopped at which prompt?)
    Install:        (completed? rebooted? login screen? logged in?)
    journalctl -b -p err:  (paste, or "no shell available")

    First thing that went wrong:
    Exact text of any error, if there is one:
    Photo/screenshot:

## What not to bother reporting

- Subjective taste about the look. The theme is untested, not finished; report
  what appeared (see the "Look" line above), not whether you like it.
- Missing applications in the lite image. It is lite on purpose.
- That it is not Windows. That is the point of the project.

## QEMU recipe

The 2026-12-30 full and lite live boots used QEMU 8.2.2 with KVM on Linux,
headless, with no disk and no network at all:

    qemu-system-x86_64 \
      -machine q35 -accel kvm -cpu host \
      -m 4096 -smp 2 \
      -vga std -display none -nic none \
      -cdrom halcora-full-YYYY.MM.DD-x86_64.iso -boot d -no-reboot \
      -monitor unix:/tmp/halcora-monitor.sock,server,nowait \
      -serial file:/tmp/halcora-serial.log

Take screenshots through the monitor with `screendump` and convert the PPM with
ffmpeg. See `docs/boot-proof/README.md` for the latest report and reproduction
commands (keys, timing, screenshot commands). If you add a network device, use
QEMU's user-mode network (`-nic user,model=virtio-net-pci`). Use 2560–3072 MB on
a 4 GB host; give the full image 4096 MB if the host has it (the 2026-12-30
boots did). For the install test, add a blank qcow2 disk (for example
`qemu-img create -f qcow2 halcora-disk.qcow2 20G` and
`-drive file=halcora-disk.qcow2,if=virtio,format=qcow2`) and boot the same disk
with `-boot c` and no `-cdrom` afterwards; remember that the installer erases
the disk you name.

## Continuous live boot proof

The `ISO` workflow runs os-kit's `bin/qemu-boot.py` through
`scripts/os-kit.sh` for the full and lite ISOs on BIOS and UEFI/OVMF. The
`live-proof` job boots the ISO with `--iso`, `--machine q35` and no NIC, waits
for the live marker `HALCORA_LIVE_READY` (written by `halcora-live-ready` once
SDDM and `plasmashell` are running), then saves `live-desktop.png`. The serial
log and screenshot are uploaded as `halcora-<tier>-<firmware>-live-proof`.
That is the automated version of the manual recipe above; the kit lives at
https://github.com/Ron-warrior/os-kit.

Run the same live proof by hand (BIOS example, full tier; swap `full` for
`lite` and add the UEFI flags for the other matrix cases):

    mkdir -p proof/full-bios
    printf 'wait 20\nshot %s/live-desktop.png\n' proof/full-bios > proof/full-bios/actions.txt
    bash scripts/os-kit.sh qemu-boot.py \
      --iso isos/halcora-full-*.iso \
      --machine q35 --mem 4096 --cpus 2 --seconds 1800 \
      --serial proof/full-bios/live.log \
      --actions proof/full-bios/actions.txt \
      --expect HALCORA_LIVE_READY --expect-early \
      -- -nic none
    grep -q HALCORA_LIVE_READY proof/full-bios/live.log
    test -s proof/full-bios/live-desktop.png

For UEFI add `--uefi --ovmf /usr/share/OVMF/OVMF_CODE_4M.fd
--ovmf-vars /usr/share/OVMF/OVMF_VARS_4M.fd` when both files exist; otherwise
add just `--uefi` so qemu-boot.py finds a complete OVMF pair. Add `--no-kvm`
when `/dev/kvm` is not readable and writable by the current user. In CI the
ISO files are downloaded into `isos/` and the proof output goes to
`proof/<tier>-<firmware>/`.

## The Windows route

On Windows, download **Halcora.exe** from the same release and double-click it.
It installs QEMU through `winget` if needed, downloads the image on first run,
checks it against `SHA256SUMS`, and opens the desktop in a separate QEMU window
titled Halcora. The Windows disk is not touched; everything is written inside
`%LOCALAPPDATA%\Halcora`. `windows/Halcora-VM.ps1` is the PowerShell fallback:

    powershell -ExecutionPolicy Bypass -File Halcora-VM.ps1

See `windows/README.md` for details. Add these to the report template:

    Route:          (Halcora.exe / Halcora-VM.ps1)
    Launcher:       (opened? which step did it stop on? QEMU installed?)
    Window:         (separate Halcora window appeared? resolution? mouse?)
    Boot time:      (seconds from starting to desktop, roughly)
