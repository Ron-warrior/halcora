# Running Halcora on Windows

Download **Halcora.exe** from
https://github.com/Ron-warrior/halcora/releases/tag/prealpha and double-click it.
No installer, no .NET runtime, nothing to configure.

Halcora runs as a window inside Windows. It does not replace Windows, and it
never changes your Windows installation: the downloaded image, the virtual disk
and the launcher's state all live under `%LOCALAPPDATA%\Halcora`.

**Status: never run on Windows.** `Halcora.exe` is compiled and its sizing logic
is self-tested by CI on a real Windows machine (`--self-test`), but nobody has
double-clicked it. The release asset is rebuilt from the repository by the
`Windows app` workflow on every change under `windows/`; its size and SHA-256 are
in `docs/boot-proof/`. Every step reports what it was doing when it fails.

## What the window does

1. It says what it is taking before it takes it — how much memory, how many
   logical processors — then
2. checks for QEMU and, if QEMU is missing, installs it with
   `winget install -e --id SoftwareFreedomConservancy.QEMU` (Windows may ask for
   permission; this needs `winget` from App Installer, which ships with Windows
   10 version 1809 and later and Windows 11),
3. downloads the image on first run from the `prealpha` release and checks it
   against the release's `SHA256SUMS`,
4. creates the virtual disk under `%LOCALAPPDATA%\Halcora` and starts QEMU with a
   window titled Halcora.

It chooses the full image on a machine with 8 GB of RAM and 4 logical
processors or more, and the lite image below that.

**How much it takes.** Computed every launch from what is actually free. On a
16 GB PC with 6 GB in use there is 10 GB free, so Halcora takes 9 GB and leaves
1 GB spare. It never takes more than three quarters of your RAM, and it takes two
fewer logical processors than the machine has so Windows stays responsive. If
the machine is busy at launch it takes one fewer still. When free memory is
short it falls back to a 512 MB floor, warns, and never takes more than is free.

**The disk.** There is no size to choose and nothing is reserved up front. The
virtual disk is a sparse qcow2 file: it starts near empty and grows only as
Halcora writes to it. The `Halcora.exe` disk is 64 GB so the installer is not
constrained, and the window shows real usage — a fresh install is a few
gigabytes, not sixty-four. Freed space returns to Windows as the guest discards
it. **Erase and start over** deletes only that virtual disk. **Start installed
system** boots the disk without the ISO once an install has written GRUB to it.

**The title bar** says Halcora, and so does the QEMU window the desktop appears
in (`-name Halcora -title Halcora`).

## If it does not start

- **Windows protects your PC.** The executable is unsigned. Click **More info**,
  then **Run anyway**.
- **QEMU installation fails.** QEMU is installed with `winget` on first run. If
  `winget` is missing or the install fails, Halcora says so and points at
  https://qemu.weilnetz.de/w64/. Install QEMU there (the default
  `C:\Program Files\qemu` is where Halcora looks), then press **Start Halcora**
  again; Halcora looks for `qemu-system-x86_64w.exe` in `Program Files\qemu`,
  `Program Files (x86)\qemu` and on `PATH`.
- **It is very slow.** Halcora asks QEMU to use Windows Hypervisor Platform
  (WHPX) first and to fall back to software emulation (TCG) when WHPX is not
  available, so this costs speed rather than working. To turn WHPX on, in an
  administrator PowerShell:

      Enable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -All

  Then restart Windows. Virtualisation must also be on in the BIOS or UEFI,
  usually called "Intel VT-x" or "SVM".
- **The image download fails the checksum.** Halcora deletes the bad file and
  says so; press **Start Halcora** again. Nothing is run from an unverified
  image.

## What it cannot do

The desktop appears in a **separate window**, titled Halcora, that belongs to the
virtual machine engine. Putting that display inside Halcora's own window means
routing it over VNC, which adds a whole class of connection failures for a
cosmetic gain. It is not done, and this file would rather say so than imply
otherwise.

It boots the ISO and the installed disk with the same QEMU defaults as the
PowerShell fallback: machine `q35`, `-vga std`, GTK display, USB tablet and user
mode networking (`-netdev user`). It does not pass a CPU model, while the
PowerShell script passes `-cpu Haswell` with WHPX and `-cpu max` with TCG.

## Without the executable

`Halcora-VM.ps1` runs the same thing through PowerShell, for machines where the
single-file executable will not start. It is in the repository's `windows/`
folder, not in the release: download `windows/Halcora-VM.ps1` from
https://github.com/Ron-warrior/halcora (or clone the repository), open a
PowerShell in that folder, then run:

    powershell -ExecutionPolicy Bypass -File .\Halcora-VM.ps1

It installs QEMU with `winget` if it is missing, downloads the same release
image and checks it against `SHA256SUMS`, creates a 20 GB sparse disk by default
and starts QEMU. Options:

- `-BootDisk` boots the installed disk instead of the ISO.
- `-Reset` deletes the virtual disk before starting.
- `-ShowCommand` prints the QEMU command line and exits without downloading or
  starting anything. CI runs this check on Windows.
- `-MemoryMB` (default 4096), `-Cpus` (default 4), `-DiskGB` (default 20).

It has never been run end to end on Windows; CI checks that it parses and that
`-ShowCommand` prints the expected command line.

There is deliberately no `.cmd` wrapper: the static preview publisher in this
project rejects `.cmd` files, and the executable is the real path anyway.

## Starting over

Delete `%LOCALAPPDATA%\Halcora`. That removes the downloaded image and the
installed system. Nothing outside that folder was ever written to.
