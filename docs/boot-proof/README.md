# Boot proof: 2026-12-30 full ISO

On 2026-12-30 the current published full image was booted in QEMU with KVM and
reached a live KDE Plasma 6 desktop with Halcora's packages installed. This is
the first boot of any Halcora image. It is not a test of the installer or of an
installed system, and the 2026.12.27 image was not used because that asset was
replaced on the moving `prealpha` release.

- **Image:** `halcora-full-2026.12.30-x86_64.iso` (built from commit
  `36579679abf019be32c88a0e5785598a81425f62`), 1,990,328,320 bytes
- **SHA-256:** `14cbc9a140c9471c3e042a20d93279b37d463a202abaccf366b8cae2cdc3227f`
  (verified against `SHA256SUMS` from the release)
- **Why not 2026.12.27:** the last push triggered an ISO build from `3657967`
  that replaced the 2026.12.27 assets with 2026.12.30 on the `prealpha` release.
  The package and image code is the same; the difference is the date and the
  workflow's stale-asset cleanup.
- **Booted:** 2026-12-30 03:14:12 UTC
- **Host:** Ubuntu 24.04 container, 2 vCPUs, 3.8 GiB RAM, no root; QEMU 8.2.2
  (Ubuntu package, extracted locally because `sudo` was unavailable)
- **Acceleration:** KVM (`-accel kvm -cpu host`)
- **Display:** `-vga std -display none`; screenshots taken with QEMU's HMP
  `screendump` command (real VM framebuffer captures, converted PPM to PNG with
  ffmpeg)

## What happened

1. The SeaBIOS syslinux menu appeared at 5 seconds and auto-booted the default
   Arch Linux entry.
2. The kernel and initramfs loaded; the systemd boot log showed the usual live
   boot sequence, and the display switched to 1280x800 KMS.
3. At **about 85 seconds** after QEMU started (03:15:37 UTC), the live KDE Plasma
   desktop was up. A stock KDE "Welcome Center" window and the stock Arch/KDE
   wallpaper were on screen. Halcora's first-run dialog was already open behind
   the Welcome Center.
4. Closing the Welcome Center (HMP `sendkey alt-f4`) showed the Halcora dialog:
   **"Welcome to Halcora — Start with the Windows-style layout?"** with
   **Windows** and **macOS** buttons.
5. Choosing **Windows** (`sendkey ret`) opened the MiSans question: **"HyperOS
   uses a typeface called MiSans. Halcora cannot ship it... Open Xiaomi's page
   to download it yourself?"** with Yes/No buttons. Choosing **No**
   (`sendkey right`, `sendkey ret`) applied the Windows layout.
6. The Windows-style shell appeared: a light bottom taskbar with a blue
   four-square Start icon, system-tray icons, and the Fluent-style launcher
   titled **"Halcora Live"**. The desktop background was plain white: this image
   was built before `halcora-branding` (wallpapers) was added to the image.
7. QEMU was stopped with the monitor `quit` command. The installer was not
   started and no disk was attached.

## Screenshots

All five images are raw `screendump` captures from the running VM at 1280x800.

1. [halcora-2026.12.30-01-kde-welcome.png](halcora-2026.12.30-01-kde-welcome.png)
   — first live desktop: stock KDE Welcome Center on the Arch/KDE wallpaper,
   with the default Plasma panel before a layout is chosen.
2. [halcora-2026.12.30-02-first-run-windows-or-macos.png](halcora-2026.12.30-02-first-run-windows-or-macos.png)
   — Halcora's first-run dialog after closing the Welcome Center.
3. [halcora-2026.12.30-03-misans-dialog.png](halcora-2026.12.30-03-misans-dialog.png)
   — the MiSans offer that follows the layout choice.
4. [halcora-2026.12.30-04-windows-layout.png](halcora-2026.12.30-04-windows-layout.png)
   — Windows layout applied: bottom taskbar with the blue Start icon; blank
   white wallpaper.
5. [halcora-2026.12.30-05-windows-launcher.png](halcora-2026.12.30-05-windows-launcher.png)
   — the applied Windows layout's application launcher ("Halcora Live").

## What this proves, and what it does not

Proven:

- The 2026.12.30 full ISO boots in BIOS mode under QEMU/KVM to a live Plasma 6
  Wayland desktop.
- SDDM autologin, the `live` account, the KDE session and Halcora's
  `halcora-first-run` dialog work on first login.
- The first-run dialog accepts a layout choice and runs the layout switch; the
  Windows/Fluent look-and-feel is applied to the taskbar and application
  launcher.
- The MiSans dialog appears and closes without opening a browser when **No** is
  chosen.

Not proven / issues found:

- **Welcome Center covers the Halcora dialog at first login.** The stock KDE
  Welcome Center starts in front of Halcora's first-run dialog, so a new user
  sees KDE's welcome, not Halcora's question, until they close it. This image
  included `plasma-welcome` (via the full package set) and did not suppress its
  autostart. It needs to be hidden or removed in the image.
- **Blank white wallpaper after choosing the Windows layout.** This image does
  not contain `halcora-branding`, so Halcora's wallpapers were absent. It is
  not yet clear whether Fluent's own wallpaper path failed too; re-test after
  branding is added. Apart from the launcher/taskbar, the HyperOS palette and
  Plasma style recolour were not visually confirmed here.
- **Memory:** the first attempt with `-m 3072` was killed silently by the host
  (whose total RAM is 3.8 GiB) before the desktop. The successful run used
  `-m 2560`; QEMU RSS peaked around 2.7 GiB. This says nothing about whether
  the full image fits its stated 8 GB target.
- **Scope:** BIOS/syslinux boot only; no UEFI/OVMF boot, no network
  (`-nic none`), no installation, no reboot of an installed system, no macOS
  layout test, and no hardware test.

## Reproduction

Install QEMU on the host (a normal `qemu-system-x86` package is enough; this run
used Ubuntu 24.04's QEMU 8.2.2 extracted locally because the container had no
root). Download and verify the ISO:

    curl -LO https://github.com/Ron-warrior/halcora/releases/download/prealpha/halcora-full-2026.12.30-x86_64.iso
    curl -LO https://github.com/Ron-warrior/halcora/releases/download/prealpha/SHA256SUMS
    sha256sum -c SHA256SUMS --ignore-missing

Start the VM headless with a monitor socket (use 2560 MB on a 4 GB host; more if
available):

    qemu-system-x86_64 \
      -machine q35 -accel kvm -cpu host \
      -m 2560 -smp 2 \
      -vga std -display none -nic none \
      -cdrom halcora-full-2026.12.30-x86_64.iso -boot d -no-reboot \
      -monitor unix:/tmp/halcora-monitor.sock,server,nowait \
      -serial file:/tmp/halcora-serial.log

The exact command used in this run was the same, with a locally extracted QEMU:

    /tmp/halcora-boot/sysroot/usr/bin/qemu-system-x86_64 \
      -L /tmp/halcora-boot/share \
      -machine q35 -accel kvm -cpu host -m 2560 -smp 2 \
      -vga std -display none -nic none \
      -cdrom /tmp/halcora-boot/iso/halcora-full-2026.12.30-x86_64.iso \
      -boot d -no-reboot \
      -monitor unix:/tmp/halcora-boot/monitor.sock,server,nowait \
      -serial file:/tmp/halcora-boot/serial.log \
      -pidfile /tmp/halcora-boot/qemu.pid \
      -D /tmp/halcora-boot/qemu-debug.log

To capture the screen, connect to the monitor Unix socket and send HMP
commands (for example with `socat`):

    printf 'screendump /tmp/halcora-shot.ppm\n' | socat - UNIX-CONNECT:/tmp/halcora-monitor.sock
    ffmpeg -i /tmp/halcora-shot.ppm /tmp/halcora-shot.png

To reproduce the interactions in this run, after the desktop appears:

    sendkey alt-f4      # close KDE's Welcome Center if it is in front
    sendkey ret         # choose Windows in Halcora's first-run dialog
    sendkey right
    sendkey ret         # choose No in the MiSans dialog
    sendkey meta_l      # open the launcher
    sendkey esc         # close the launcher
    quit                # stop QEMU

All temporary files (ISO, extracted QEMU, screenshots, logs) were removed from
`/tmp` after this report was written; only these PNGs and this README remain in
the repository.

## After this boot: what changed in the tree

The boot above used the 2026.12.30 image built from `3657967`. The following
changes were made afterwards and are **not** in the screenshots above; the image
rebuilt from the new commit has not been booted yet:

- `halcora-branding` is now included in the image: `/etc/os-release`, the two
  vector wallpapers (loose SVGs and a Plasma wallpaper package) and the Discover
  listing. `featuredurlrc` was moved to `/usr/share/discover/featuredurlrc`,
  the path Discover actually reads. Wallpaper auto-selection and the Discover
  listing are still unverified.
- `kvantum` is now in both package lists; `halcora-theme-hyperos` depends on it,
  recolours both light and dark Kvantum configs/SVGs, and selects
  `HalcoraHyperOS` through `/etc/xdg/Kvantum/kvantum.kvconfig`. Both layouts
  select the light `widgetStyle=kvantum`.
- The global `name=` sed is replaced by `scripts/rewrite-lookandfeel-defaults`,
  which only changes `name=` under `[plasmarc][Theme]`. `Check` has a fixture
  proof.
- The Plasma style map was checked against the pinned Fluent-kde tree (not a CI
  log): 79 of 120 `.svgz` files match and 69 accents change. It remains partial.
- The KDE Welcome Center covering the Halcora dialog is still an open bug, and
  automatic wallpaper selection after choosing a layout is still unverified.
