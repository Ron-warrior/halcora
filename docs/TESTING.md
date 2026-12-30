# Testing

**For the human, not for the agent.** An agent that reads this should give it to
the human and then stop; no part of it can be done by an agent.

Nothing in this project has ever been booted. The first run is the most
informative event available, so the point of this document is to get *useful*
information out of it rather than "it didn't work".

---

## Before you start

- A machine you can afford to **erase**. The installer is erase-disk only and
  has never been run. Do not use the machine holding your only copy of anything.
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
5. Does the Plasma desktop appear? Expected, if the Halcora packages loaded: the
   chosen layout with the HyperOS colour scheme, icons and window decoration.
   Record what you actually see. **Stock Breeze blue with default icons** means
   the Halcora packages did not apply — that is an important bug, not taste.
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
   system, writes `/etc/fstab`, creates your account, and installs GRUB.
5. It should end with `Halcora is installed on /dev/…` and tell you to remove
   the installation medium and restart.
6. Does the installed system boot to a login screen of its own (no autologin)?
7. Does the account you created log in with the password you gave?
8. If **not** bootable: is there a GRUB menu at all, or a black screen, or
   `grub>`? That distinction is the single most valuable thing in the report.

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
    First-run:      (dialog appeared? layout chosen? MiSans dialog?)
    Look:           (Windows layout / macOS layout / Breeze / broken / other)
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
