# halcora-migrate

Copy a Windows user's files onto Halcora, read-only (ADR-10).

The package installs three files:

- `/usr/bin/halcora-migrate` — the command. Mounts the Windows NTFS volume
  read-only, refuses a volume whose dirty flag is set, copies `Documents`,
  `Desktop`, `Downloads`, `Pictures`, `Music` and `Videos` into
  `~/Imported from Windows`, and never writes to the Windows side.
- `/usr/bin/halcora-import` — the launcher. Opens a Konsole window titled
  "Import Files from Windows" and runs `halcora-migrate` as root through
  `sudo` (passwordless on the live account, or the user's own password on an
  installed system) or `pkexec`.
- `/usr/share/applications/halcora-import.desktop` — **Import Files from
  Windows** in the application menu, which runs `halcora-import`.

## From a terminal

    sudo halcora-migrate                 # the single NTFS partition, if there is one
    sudo halcora-migrate /dev/nvme0n1p3  # or name the Windows volume
    sudo halcora-migrate /dev/nvme0n1p3 Alice   # pick one of several profiles
    halcora-migrate --help

## Volume checks

`ntfsinfo -f -m` dumps the NTFS volume flags without mounting or writing
anything. Bit 0 (`Volume Flags: 0x0001`) is the dirty flag Windows sets when it
did not shut down cleanly, including Fast Startup and hibernation; a set dirty
flag is refused with the "boot Windows once and shut down" message. The same
dump proves the device is NTFS at all.

`ntfsfix -n` is not used: on ntfs-3g 2022.10.3 it prints the same
"processed successfully" lines for a dirty and a clean volume.

## What has been tested

- `migrate.sh` and `halcora-import` parse (`sh -n`).
- The volume selection, dirty-flag, corrupt-volume, profile selection and copy
  loop paths were run under `unshare -Ur` with stub `lsblk`, `ntfsinfo`, `mount`
  and `rsync` commands, and the flag parser was run on the real `ntfsinfo -f -m`
  output of `mkntfs` images with the dirty flag cleared and set (ntfs-3g
  2022.10.3 from Ubuntu 24.04).
- `package()` installs all three files with the right modes.

## What has not been tested

Mounting and copying from a real Windows NTFS volume, with `ntfs-3g` from Arch,
has not been run yet. On the live account the `pkexec` path needs
`/usr/bin/halcora-migrate` granted in the live polkit rule; without that rule
the live account's path only works if it has passwordless sudo.
