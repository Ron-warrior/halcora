# Boot proof: 2026-12-30 full and lite ISOs (commit 86c91e3)

On 2026-12-30 the full and lite images built from commit
`86c91e39a6a1453320bd62efecd7890fab2f9514` were booted in QEMU with KVM and
reached live KDE Plasma 6 Wayland desktops. This is the third boot of a Halcora
image and the first with the fixes for KDE Welcome Center auto-opening, the
Fluent layout's invalid `/home/vince` wallpaper path, and the ungenerated
`en_US.UTF-8` locale.

It is not a test of the installer or of an installed system. UEFI, network,
sound, real hardware and the macOS layout remain untested.

- **Workflows:** Check run
  [52679615882](https://github.com/Ron-warrior/halcora/actions/runs/52679615882)
  completed **success**; ISO run
  [52679615884](https://github.com/Ron-warrior/halcora/actions/runs/52679615884)
  completed **success** for both full and lite and published the `prealpha`
  release from `86c91e3`. Pages run 52679614365 completed success and the live
  page returned HTTP 200 and matched `index.html` byte for byte before this
  docs-only commit.
- **Full image booted:** `halcora-full-2026.12.30-x86_64.iso`
  - Size: **1,992,196,096 bytes** (1.86 GiB)
  - SHA-256: `ff8a01147bf49089f93af196e33989fe62dac809aeed44fe49bc7728ef5d7161`
  - Verified against the release `SHA256SUMS`.
- **Lite image booted:** `halcora-lite-2026.12.30-x86_64.iso`
  - Size: **1,549,041,664 bytes** (1.44 GiB)
  - SHA-256: `c1ae2b244c9bba4bcd703f0a8fb56d8d837a60d23ec68d7c2d3dbe610d315cc0`
  - Verified against the release `SHA256SUMS`.
- **Other release assets:** `SHA256SUMS` (202 bytes, SHA-256
  `3f87aa03c5f049c74523d7f89d1d5b4674012b5ba4b03e54e643286240de87a0`);
  `Halcora.exe` is unchanged from `3657967` (65,877,761 bytes, SHA-256
  `2817443f9bca8fe96276b9fc07e71bbef87c589ca0c0dd244c36dc2129533623`).
- **Booted:** 2026-12-30; full VM started 05:01:53 UTC and its live desktop was
  captured 05:03:33 UTC (~100 s); lite VM started 05:10:26 UTC and its live
  desktop was captured 05:12:11 UTC (~105 s).
- **Host / QEMU:** Ubuntu 24.04 container, 2 vCPUs, 7.8 GiB RAM, no root. QEMU
  8.2.2 (`1:8.2.2+ds-0ubuntu1.20`, extracted locally from Ubuntu `.deb`
  packages), KVM, `-machine q35 -accel kvm -cpu host -m 4096 -smp 2 -vga std
  -display none -nic none -cdrom <iso> -boot d -no-reboot`, HMP monitor socket,
  BIOS/syslinux default entry, no disk attached, no NIC. Screenshots are raw
  QEMU HMP `screendump` framebuffer captures at 1280x800, converted from PPM to
  PNG.
- **Detailed notes:** [86c91e3-boot-notes.md](86c91e3-boot-notes.md).

## Screenshots: full image

1. [halcora-2026.12.30-final-first-run.png](halcora-2026.12.30-final-first-run.png)
   — first live desktop. Halcora's **"Welcome to Halcora — Start with the
   Windows-style layout?"** dialog is in front; **no KDE Welcome Center** is
   open or covering it. The pre-layout desktop still shows the stock KDE
   wallpaper because no layout has been chosen yet.
2. [halcora-2026.12.30-final-misans.png](halcora-2026.12.30-final-misans.png)
   — after choosing **Windows**: the MiSans Yes/No dialog is in front, with the
   **Halcora wallpaper** and light Windows-style taskbar already applied behind
   it.
3. [halcora-2026.12.30-final-windows-desktop.png](halcora-2026.12.30-final-windows-desktop.png)
   — after choosing **No** to MiSans: the full Windows-style desktop with the
   **Halcora wallpaper** (pale blue/white artwork, not the stock KDE flower),
   light taskbar, blue four-square Start button and HyperOS-light shell colours.
4. [halcora-2026.12.30-final-config.png](halcora-2026.12.30-final-config.png)
   — Konsole output from the live desktop:
   - `cat /etc/os-release`: `NAME="Halcora"`, `PRETTY_NAME="Halcora
     (prealpha)"`, `ID=halcora`, `IMAGE_ID=halcora-full`,
     `IMAGE_VERSION=2026.12.30`.
   - `kreadconfig6 --file kdeglobals --group KDE --key widgetStyle` →
     `kvantum`; `--group General --key ColorScheme` → `HalcoraHyperOSLight`.
   - `kreadconfig6 --file plasmarc --group Theme --key name` →
     `HalcoraHyperOS`.
   - `grep -E "Image|SlidePaths"
     /home/live/.config/plasma-org.kde.plasma.desktop-appletsrc` →
     `Image=file:///usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`
     and `SlidePaths=/usr/share/plasma/wallpapers,/usr/share/wallpapers`; no
     `/home/vince` path remains.
   - `cat /etc/locale.conf` → `LANG=C.UTF-8`; no Qt locale warning appears.
5. [halcora-2026.12.30-final-locale.png](halcora-2026.12.30-final-locale.png)
   — `locale` reports `C.UTF-8` values with no warning.
6. [halcora-2026.12.30-final-dolphin.png](halcora-2026.12.30-final-dolphin.png)
   — Dolphin open on the Halcora desktop: a Qt/Kvantum-styled window (dark
   titlebar, light widgets) over the Halcora wallpaper.

## Screenshots: lite image

7. [halcora-2026.12.30-final-lite-first-run.png](halcora-2026.12.30-final-lite-first-run.png)
   — lite first live desktop: Halcora's first-run dialog in front with **no KDE
   Welcome Center** covering it (stock KDE wallpaper before layout selection).
8. [halcora-2026.12.30-final-lite-desktop.png](halcora-2026.12.30-final-lite-desktop.png)
   — lite after choosing **Windows** and **No** to MiSans: Halcora wallpaper and
   the Windows-style light taskbar, matching the full image's shell.

## Proven

- Both full and lite 2026.12.30 images built from `86c91e3` boot in BIOS mode
  under QEMU/KVM to live Plasma 6 Wayland desktops.
- The pre-seeded `~/.config/plasma-welcomerc` stops KDE Welcome Center from
  auto-opening: on first live login Halcora's first-run dialog is the front
  window in both images, with no Welcome Center covering it.
- The Windows layout selects the Halcora wallpaper from
  `/usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`; the desktop
  config no longer contains the upstream `/home/vince/...` path, and the stock
  KDE flower is gone after the layout is applied.
- Branding is active: `NAME="Halcora"`, `ID=halcora`,
  `IMAGE_ID=halcora-full`, `IMAGE_VERSION=2026.12.30`.
- Kvantum is the Qt widget style (`widgetStyle=kvantum`), the
  `HalcoraHyperOSLight` colour scheme and `HalcoraHyperOS` Plasma style are
  selected, and Qt applications launch with styled windows (Konsole, Dolphin).
- The locale is `C.UTF-8`; `locale` reports UTF-8 values and the earlier Qt
  locale warnings are gone.

## Not proven / still untested

- **Installer:** `halcora-install` was never started; no disk was attached and no
  install or installed-system reboot was attempted.
- **Firmware / hardware:** UEFI/OVMF was not tested (BIOS/syslinux only); no
  network (`-nic none`), sound, or real hardware was tested.
- **macOS layout:** not applied or tested; only the Windows layout was chosen in
  both final boots. `halcora-layout` calls `plasma-apply-wallpaperimage` for
  either layout, but the macOS path was not exercised.
- **Discover:** the featured store listing was not opened in Discover.
- **Wallpaper picker:** the desktop `Image=` path and wallpaper file were
  proven; the `/usr/share/wallpapers/Halcora` picker metadata was not separately
  audited.
- **KDE Welcome Center:** it remains installed and launchable by hand; manual
  launch was not tested.
- **Theme completeness:** the Plasma style recolour is still partial (41 of 120
  `.svgz` files untouched, Breeze base colours remain, Kvantum SVG shapes are
  still Fluent's); screenshots show the HyperOS light shell, not a pixel-level
  audit.
- **Windows launcher / migration / existing Plasma:**
  `Halcora.exe` was never double-clicked by a person, `halcora-migrate` never
  ran on NTFS, and `packages/install-existing-plasma.sh` never ran.

## Reproduction

Download and verify the release assets:

    curl -LO https://github.com/Ron-warrior/halcora/releases/download/prealpha/halcora-full-2026.12.30-x86_64.iso
    curl -LO https://github.com/Ron-warrior/halcora/releases/download/prealpha/SHA256SUMS
    sha256sum -c SHA256SUMS --ignore-missing

Start the VM headless with a monitor socket and serial log (use the lite ISO
name for the lite run):

    qemu-system-x86_64 \
      -machine q35 -accel kvm -cpu host \
      -m 4096 -smp 2 \
      -vga std -display none -nic none \
      -cdrom halcora-full-2026.12.30-x86_64.iso -boot d -no-reboot \
      -monitor unix:/tmp/halcora-monitor.sock,server,nowait \
      -serial file:/tmp/halcora-serial.log

Capture the screen through the HMP monitor and convert PPM to PNG:

    printf 'screendump /tmp/halcora-shot.ppm\n' | socat - UNIX-CONNECT:/tmp/halcora-monitor.sock
    ffmpeg -i /tmp/halcora-shot.ppm /tmp/halcora-shot.png

The first-run dialog can be answered with HMP `sendkey`:
`ret` chooses Windows; `right` then `ret` chooses No to MiSans. The desktop
appears about 100–105 s after QEMU starts. Full details and exact timings are in
[86c91e3-boot-notes.md](86c91e3-boot-notes.md).

## Earlier boots (history)

- **First boot, 2026-12-30 (`3657967`, full, pre-fix):**
  [halcora-2026.12.30-01-kde-welcome.png](halcora-2026.12.30-01-kde-welcome.png),
  [-02-first-run-windows-or-macos.png](halcora-2026.12.30-02-first-run-windows-or-macos.png),
  [-03-misans-dialog.png](halcora-2026.12.30-03-misans-dialog.png),
  [-04-windows-layout.png](halcora-2026.12.30-04-windows-layout.png),
  [-05-windows-launcher.png](halcora-2026.12.30-05-windows-launcher.png).
  That image predated branding and Kvantum, and KDE Welcome Center covered the
  first-run dialog.
- **Second boot, 2026-12-30 (`f3e282a`, full, pre-fix):**
  [f3e282a-boot-notes.md](f3e282a-boot-notes.md) and the
  `halcora-2026.12.30-rebuild-*.png` captures. It confirmed branding and
  Kvantum config were present, and found the Welcome Center, `/home/vince`
  wallpaper path and locale bugs fixed in `86c91e3`.
