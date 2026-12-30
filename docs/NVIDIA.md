# NVIDIA graphics and chwd

**Status: no NVIDIA driver ships in Halcora, and nothing installs one.** The live
image boots on **nouveau** by default. It also has a second UEFI boot entry
labelled **(NVIDIA)** that only blacklists nouveau; it does not load a
proprietary driver because none is in the image. `chwd` is not in the image and
is not called by the installer. None of this has been tested on NVIDIA
hardware. The target machine (i7-10700F, RTX 2060) has never booted Halcora.

This page says what exists today, what the `chwd` path would have to do, and
what a user of the current prealpha can try at their own risk.

## What exists today

- **Default live entry:** the kernel loads **nouveau**. This was seen in QEMU
  with no real NVIDIA GPU; it has not been seen on the RTX 2060.
- **Second UEFI entry `(NVIDIA)`:** `iso/build.sh` copies each archiso UEFI
  loader entry and adds
  `module_blacklist=nouveau,nouveau_drm nouveau.modeset=0` to the kernel
  options. It exists only for UEFI/systemd-boot; the BIOS/syslinux menu has one
  entry. On a machine whose only GPU is NVIDIA this entry boots **without any
  GPU driver** (the firmware's simple framebuffer only). It is the hook for a
  future image or installed system that has the proprietary driver, not a
  working NVIDIA path by itself.
- **Installed system:** `halcora-install` does not install a driver, does not
  ask about a GPU, and does not add kernel options. The installed system uses
  the same kernel and the same nouveau/default entry as the live image.
- **No `chwd`, no `nvidia-utils`, no `nvidia-open`:** none of them is in
  `iso/profile/packages-*.x86_64`, and none is in either ISO built from
  `831c504`.

Decisions behind this are in [DECISIONS.md](DECISIONS.md): ADR-8 chose
`nvidia-open` for Turing and later, installed by `chwd` during installation,
plus the two live boot entries. ADR-16 then closed automatic install-time
driver installation, because the installer is offline and cannot fetch a
driver. ADR-16 lists three ways out and leaves the choice open:

1. put the driver in the image (does not fit: the full `831c504` ISO is
   1,992,196,096 bytes, 155,287,552 bytes under GitHub's 2 GiB asset limit, and
   `nvidia-open` + `nvidia-utils` is a few hundred megabytes);
2. make the driver step network-dependent (breaks an offline install, and a
   machine with unsupported Wi-Fi may have no network at all);
3. build a second ISO variant with the driver (doubles the build and test
   surface).

Until one is chosen, no driver is installed. See also
[ARCHITECTURE.md](ARCHITECTURE.md) and [REUSE.md](REUSE.md).

## The target machine and hybrid graphics

- **Target desktop:** Intel i7-10700F and GeForce RTX 2060 (Turing). The
  i7-10700F has **no integrated GPU**, so this machine is single-GPU NVIDIA.
  Turing is supported by NVIDIA's open kernel modules (`nvidia-open`,
  `nvidia-open-dkms`), which is why ADR-8 names them, and `nvidia-utils`
  enables `nvidia_drm.modeset=1` by default since 560.35.03-5.
- **Hybrid laptops are the general case.** Most laptops that arrive from
  Windows have an Intel or AMD integrated GPU (i915/xe or amdgpu) that drives
  the built-in screen, plus a separate NVIDIA GPU that renders on request
  (PRIME render offload) or, on some machines, can drive the screen directly
  through a firmware MUX switch. The target desktop does not exercise this
  path, so it needs its own test machine.
- **What hybrid needs:**
  - the integrated GPU driver stays loaded and keeps the display;
  - the NVIDIA driver and userspace are installed for the NVIDIA GPU, and
    nouveau is kept from claiming that GPU;
  - `nvidia_drm.modeset=1` (and `nvidia_drm.fbdev=1`) is on the kernel command
    line;
  - a render-offload command works: `prime-run` (from the `nvidia-prime`
    package) or `__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia
    <program>`;
  - `nvidia-smi` lists the NVIDIA GPU, while the desktop keeps running on the
    integrated GPU;
  - Wayland and X11 must both be checked. If the Wayland session fails, check
    whether the X11 session starts before blaming the driver.
- **Never blacklist nouveau before the NVIDIA driver is installed and the
  initramfs is rebuilt.** On a single-GPU NVIDIA machine that produces a
  system with no GPU driver at all: a black screen or a low-resolution console
  if the bootloader is still usable. The installer must install and verify the
  driver first, then write the blacklist, then rebuild the initramfs, and undo
  the blacklist if any step fails. The existing `(NVIDIA)` live entry already
  blacklists nouveau while the driver is absent; do not select it expecting
  acceleration today.

## chwd: what it is and the intended install-time path

`chwd` is CachyOS's hardware-configuration tool (GPL-3.0, Rust). It detects
the machine's devices and installs the matching driver profile. Its profiles
include `nvidia-open-dkms`, `nvidia-dkms-580xx`, `nouveau`, Intel, AMD, Mac T2,
handhelds and VMs. [REUSE.md](REUSE.md) records it as the preferred tool,
names `chwd -a` as the installer entry point, and notes it is packaged
standalone for Arch.

**None of that exists in Halcora yet.** `chwd` is not in any official Arch
repository, is not in the image, and is not called by `halcora-install`. The
rest of this section is a design for the day ADR-16 is settled, not a
description of working code.

### Blockers to settle first

1. **Pick an ADR-16 option.** Without network at install time, `chwd` can
   only work from a local repository baked into the image or a second ISO.
   With network, the installer needs a working connection and must say so
   plainly.
2. **Make `chwd` and the driver packages available to the installer.** For an
   offline path they would have to be in the image or on the ISO; for a
   network path the installer needs `pacman` mirrors, a keyring and a working
   link inside the live session.
3. **Size.** `nvidia-open` plus `nvidia-utils` (plus `lib32-nvidia-utils` if
   32-bit applications are wanted) will not fit in the current full image; see
   ADR-16.
4. **No GPU detection tool in the image.** `pciutils` (`lspci`) is not in
   `iso/profile/packages-*.x86_64`. Detection can read
   `/sys/bus/pci/devices/*/vendor` and `class` directly, or `pciutils` can be
   added.

### Proposed installer steps

These go in `iso/overlay/usr/local/bin/halcora-install` after the account is
created and before the bootloader step, so the initramfs and GRUB configuration
are built once with the final driver settings.

1. **Detect the GPU.** Look for PCI devices with vendor `0x10de` and display
   class `0x030000` or `0x030200`. Record whether an Intel (`0x8086`) or AMD
   (`0x1002`) display device is also present; that is the hybrid case.
2. **Classify the NVIDIA GPU.** Turing (TU10x/TU11x/TU117) and newer use
   `nvidia-open` / `nvidia-open-dkms`; older cards need a legacy proprietary
   branch. State the detected card and the profile in plain words.
3. **Ask one question.** In the existing Konsole installer, ask whether to
   install the NVIDIA driver now. If the chosen ADR-16 path is offline, say
   that it is unavailable in this build rather than pretending to install it.
   With the network path, warn that it needs a connection and fail cleanly if
   there is none.
4. **Install inside the target, not the live session.** Run `chwd -a` (or the
   profile-specific command) through `arch-chroot "$TARGET"` so the packages
   land on the installed disk. Verify with `arch-chroot "$TARGET" pacman -Q`
   that the driver packages are present before going on. On hybrid machines,
   keep the integrated GPU driver and do not remove it.
5. **Configure the kernel and initramfs.** On the installed system:
   - add `nvidia_drm.modeset=1 nvidia_drm.fbdev=1` to
     `GRUB_CMDLINE_LINUX_DEFAULT` in `/etc/default/grub`;
   - write `/etc/modprobe.d/halcora-nvidia.conf` with `blacklist nouveau` and
     `options nouveau modeset=0` (only after step 4 succeeded, and only for
     the NVIDIA GPU; the integrated GPU driver is not affected);
   - if early KMS is wanted, add `nvidia`, `nvidia_modeset`, `nvidia_uvm`,
     `nvidia_drm` to `MODULES` in `/etc/mkinitcpio.conf` (DKMS profiles need
     the matching `linux-headers`, for example `linux-headers` for `linux` or
     `linux-lts-headers` for `linux-lts`);
   - run `mkinitcpio -P` and `grub-mkconfig -o /boot/grub/grub.cfg` inside the
     chroot, and fail the installer step if either command fails.
6. **Hybrid extras.** On an iGPU + NVIDIA laptop, keep the display on the
   integrated GPU, install `nvidia-prime` for `prime-run`, and mention
   `nvidia-smi` and PRIME offload in the closing message. Do not blacklist the
   integrated GPU driver.
7. **Rollback.** If the first boot with the driver fails, the live USB and the
   installed system's TTY are the recovery paths. From the installed system:
   remove the blacklist file and the two kernel options, run `mkinitcpio -P`
   and `grub-mkconfig`, then remove the driver packages with `pacman -Rns`.
   The installer should print this rollback in its closing message on NVIDIA
   machines.

### What would prove it

None of this has been run on NVIDIA hardware. The proof has to be a real
machine (the 10700F/RTX 2060 desktop and a hybrid laptop), because QEMU cannot
pass through the only GPU on the target host (see
[ARCHITECTURE.md](ARCHITECTURE.md)). A complete report would show:

- install completes and prints that the NVIDIA profile was installed;
- the installed system boots with Secure Boot off to a Plasma desktop, with no
  black screen and no `nouveau` loaded (`lsmod | grep -E 'nvidia|nouveau'`);
- `nvidia-smi` lists the RTX 2060 and the driver version, and
  `cat /proc/driver/nvidia/version` prints the kernel module version;
- `journalctl -b -p err` has no `NVRM` errors;
- a GL/Vulkan probe reports the NVIDIA renderer (for example
  `glxinfo -B` from `mesa-utils`, or `eglinfo`), and on a hybrid laptop
  `prime-run glxinfo -B` does too while the desktop still runs on the iGPU;
- suspend and resume work;
- screenshots and the command output are committed under `docs/boot-proof/`.

## Manual steps for the current prealpha (untested, not supported)

There is no supported NVIDIA path yet. If you want to try the proprietary
driver on an installed Halcora system, do it at your own risk and keep the live
USB stick nearby. **Do not try this in the live session and expect it to carry
over:** `halcora-install` copies the read-only squashfs image to disk, so
packages installed in the running live session are not part of the installed
system.

Sketch for an installed system with network (Turing or newer; substitute the
right package on older cards):

    sudo pacman -Syu
    sudo pacman -S --needed pciutils
    lspci -k | grep -A 3 -E 'VGA|3D'          # confirm the GPU and current driver
    uname -r; pacman -Q linux                 # match the headers to your kernel
    sudo pacman -S nvidia-open nvidia-utils linux-headers
    # add nvidia_drm.modeset=1 nvidia_drm.fbdev=1 to GRUB_CMDLINE_LINUX_DEFAULT
    sudoedit /etc/default/grub
    printf 'blacklist nouveau\noptions nouveau modeset=0\n' |
      sudo tee /etc/modprobe.d/halcora-nvidia.conf
    sudo mkinitcpio -P
    sudo grub-mkconfig -o /boot/grub/grub.cfg
    sudo reboot

Then check `nvidia-smi`, `lsmod | grep nvidia` and
`journalctl -b -p err`. If the machine does not boot, use the live USB to
remove `/etc/modprobe.d/halcora-nvidia.conf`, or edit the GRUB entry at boot to
drop the two `nvidia_drm` options, and remove the driver packages.

On a hybrid laptop, add `sudo pacman -S nvidia-prime` and use `prime-run
<program>`; keep the integrated GPU driver in place. On a pre-Turing card use
the Arch packages for that branch (`nvidia`, `nvidia-lts` or the matching
`nvidia-*-dkms`) instead of `nvidia-open`.

These are starting points, not a tested recipe. Report what happened, with
`journalctl -b -p err` and `nvidia-smi`, so the real installer path can be
built from evidence. Secure Boot must stay off for the unsigned image; see
[SECURE-BOOT.md](SECURE-BOOT.md).
