# Secure Boot

**The Halcora ISO is unsigned, and Secure Boot support is not built yet.**
Every boot test recorded in `docs/boot-proof/` ran with **Secure Boot off**:
QEMU/OVMF with the plain `OVMF_CODE_4M.fd` code image and fresh
`OVMF_VARS_4M.fd` variables. No signed ISO, signed bootloader, shim or signed
kernel exists in this repository, and no boot has been tried with Secure Boot
enabled. This page says what that means, what to do on real firmware, and how
a signed build and own-key enrolment would work.

## What "unsigned" means

With Secure Boot enabled, UEFI firmware checks the digital signature of every
EFI executable it launches against the keys in its firmware database (`db`),
or against a MOK (Machine Owner Key) list when a Microsoft-signed **shim** is
the first stage. If the signature is missing or not trusted, the firmware
refuses to run the binary. On most machines that looks like a "Security
Violation", "no bootable device" or "Invalid signature" message, or a return to
the firmware boot menu. It is not a Halcora bug.

Halcora's current images and installs contain only unsigned pieces:

- **Live ISO:** archiso's UEFI boot uses systemd-boot, with
  `EFI/BOOT/BOOTX64.EFI` (and the systemd-boot copy) on the ISO. These binaries
  are not signed by Microsoft, a Linux distribution or Halcora.
- **Installed system:** `halcora-install` runs `grub-install` for
  `x86_64-efi`, which writes GRUB's EFI binary (`EFI/BOOT/BOOTX64.EFI` for the
  removable fallback, and a named `EFI/Halcora/...` path when a named entry is
  made). Nothing signs it. The kernel in `/boot/vmlinuz-linux` and the GRUB
  configuration are unsigned too.
- **No shim and no key:** the image does not contain a Microsoft-signed shim,
  does not enrol a Halcora key, and does not ship `sbctl`, `sbsigntools`,
  `mokutil` or `efitools`.

So on a machine with Secure Boot on, the firmware refuses the ISO (live) and
refuses the installed system's GRUB before any Halcora code runs. The only
supported way to boot the current prealpha is to **turn Secure Boot off** in
the firmware settings. [TESTING.md](TESTING.md) says the same for testers.

## Turning Secure Boot off, honestly

- It lowers protection on that machine: unsigned bootloaders and kernels can
  run, and anything that can write to the boot chain is not stopped by
  firmware.
- On a Windows dual-boot machine, changing Secure Boot state can make Windows
  ask for the **BitLocker recovery key** on the next boot. Have the key ready
  before you touch firmware settings. Windows may also report that Secure Boot
  is disabled.
- Some anti-cheat and corporate software requires Secure Boot. Re-enable it if
  you stop using Halcora, and expect the same firmware changes again.
- On many boards, Secure Boot can only be disabled after clearing or changing
  the setup of keys. Note what the original state was so you can restore it.

## Enrolling your own key (real UEFI firmware)

You can make your own machine trust binaries you sign, without Microsoft. The
usual Arch tool is [`sbctl`](https://github.com/Foxboron/sbctl), which is in
the Arch repositories. It is **not** in the Halcora image; install it on an
installed Halcora system with network:

    sudo pacman -S sbctl
    sbctl status

`sbctl status` prints the Secure Boot state, the Setup Mode state and whether
keys are enrolled. To enrol your own keys:

1. **Enter Setup Mode.** In firmware setup, disable Secure Boot and clear the
   Platform Key (PK) — often a "Restore Factory Keys" / "Delete all Secure
   Boot keys" action, or a "Setup Mode" switch. Firmware in Setup Mode accepts
   new keys. `bootctl status` or `sbctl status` should then report Secure
   Boot as disabled and Setup Mode as enabled.
2. **Create keys.** `sudo sbctl create-keys` writes your PK, KEK and db keys to
   `/var/lib/sbctl`. Back that directory up; losing it means signing again
   after a firmware reset.
3. **Enrol keys.** `sudo sbctl enroll-keys --microsoft` enrols your keys and
   keeps Microsoft's CA certificates in `db`/`KEK`. Keeping Microsoft's CAs
   matters on dual-boot machines and for option ROMs and other signed
   loaders. `sudo sbctl enroll-keys` without `--microsoft` enrols only your
   keys and may stop Windows or other signed tools from booting.
4. **Sign what firmware and GRUB start.** With GRUB installed by Halcora:

       sudo sbctl sign -s /boot/efi/EFI/BOOT/BOOTX64.EFI
       sudo sbctl sign -s /boot/efi/EFI/Halcora/grubx64.efi   # if this file exists
       sudo sbctl sign -s /boot/vmlinuz-linux
       sudo sbctl sign-all
       sudo sbctl verify

   `sbctl sign -s` records the file so `sbctl sign-all` signs it again later;
   the `sbctl` package installs a pacman hook that re-signs kernels after an
   update. Sign the EFI binary your firmware actually launches: the removable
   fallback `\EFI\BOOT\BOOTX64.EFI` if that is the boot entry, or the named
   Halcora binary if the installer created one. `sbctl verify` lists any
   unsigned EFI binaries in `/boot`. On Halcora the EFI System Partition is
   mounted at `/boot/efi`, so the removable fallback is
   `/boot/efi/EFI/BOOT/BOOTX64.EFI` and the named binary is
   `/boot/efi/EFI/Halcora/grubx64.efi`. Whether GRUB then accepts an unsigned
   kernel depends on the boot chain; sign `/boot/vmlinuz-linux` as above and
   test with Secure Boot on.
5. **Re-enable Secure Boot** in firmware setup and boot. If it fails, turn
   Secure Boot off again; the firmware's key menu can clear your keys if you
   need to start over.

`sbctl` is not tested with Halcora. The command names above follow its normal
use on Arch; check `sbctl --help` for your version.

### MOK and shim

`mokutil --import` enrols a key into the MOK list, which is read by **shim**,
not by firmware directly. Shim is signed by Microsoft, and it verifies the next
stage (GRUB or the kernel) against MOK keys. Halcora does not ship shim, and
Arch's official repositories do not ship a signed shim; a `shim-signed`
package comes from the AUR. So plain `mokutil --import` on the current ISO or
installed system does **not** make it boot with Secure Boot on: there is no
shim in the chain to read the MOK list. MOK only becomes relevant if a future
signed image uses a Microsoft-signed shim as its first stage.

## A signed build: what would have to change

None of this exists yet. It is the realistic path if Secure Boot support is
added to the project:

1. **Choose the chain.** Either:
   - **own keys in firmware `db` (no shim):** sign the live ISO's
     systemd-boot EFI binary and the installed system's GRUB EFI binary and
     kernel with your own key, as in the sbctl section; or
   - **shim + MOK:** ship a Microsoft-signed shim as `EFI/BOOT/BOOTX64.EFI`,
     sign GRUB and the kernel with a key enrolled in MOK (`mokutil --import`),
     and sign the shim's vendor certificate. This needs a signed shim, which
     the project does not have.
2. **Sign the live path.** The live ISO boots via systemd-boot and loads the
   kernel and initramfs from the ISO. That path needs its own signing design
   (signed EFI binary plus verified kernels or unified kernel images), not just
   a signed installed system.
3. **Sign the installed path.** `halcora-install` would install a signed GRUB
   build and sign `/boot/vmlinuz-linux` (or install a signed unified kernel
   image), and would add the signing step to `grub-mkconfig`/`mkinitcpio`
   hooks so kernel updates stay signed.
4. **Test on OVMF first.** Use the Secure Boot OVMF files (the `secboot` code
   image with the Microsoft-signed `ms` variables image; names differ by
   distribution, for example `OVMF_CODE_4M.secboot.fd` and
   `OVMF_VARS_4M.ms.fd` in Ubuntu's `ovmf` package). Booting the current
   unsigned ISO with those files should be refused; that refusal is the
   baseline test and has **not** been run in this repository either. To test
   your own keys in a VM, either enrol them into a copy of the variables file
   before boot (for example with `virt-fw-vars` from `virt-firmware`) or boot
   OVMF in Setup Mode, clear the keys in its firmware menu and run the sbctl
   steps inside the VM.
5. **Record the proof.** A real Secure Boot test would commit screenshots of
   the firmware refusal with the unsigned ISO, `sbctl status`, `sbctl verify`,
   and a successful boot with Secure Boot on after signing, plus the firmware
   and OVMF file names used.

Until then, Secure Boot stays in the "untested" list in
[STATE.md](STATE.md), [TESTING.md](TESTING.md) and the README. NVIDIA drivers
are the other hardware gap; see [NVIDIA.md](NVIDIA.md).
