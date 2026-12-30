# Final 2026.12.30 boot proof — commit 86c91e3

Third QEMU/KVM boot of the 2026.12.30 image, testing the build from commit
`86c91e39a6a1453320bd62efecd7890fab2f9514` that fixes KDE Welcome Center
auto-opening over Halcora's first-run dialog, the Fluent layout's invalid
`/home/vince` wallpaper path, and the ungenerated `en_US.UTF-8` locale.

- **Workflows:** Check run
  [52679615882](https://github.com/Ron-warrior/halcora/actions/runs/52679615882)
  completed **success**; ISO run
  [52679615884](https://github.com/Ron-warrior/halcora/actions/runs/52679615884)
  completed **success** at 05:00:50 UTC for both full and lite, and replaced the
  `prealpha` release assets from `86c91e3`.
- **Full image booted:** `halcora-full-2026.12.30-x86_64.iso`
  - Size: **1,992,196,096 bytes** (1.86 GiB)
  - SHA-256: `ff8a01147bf49089f93af196e33989fe62dac809aeed44fe49bc7728ef5d7161`
  - Verified against the release `SHA256SUMS`.
- **Lite image booted:** `halcora-lite-2026.12.30-x86_64.iso`
  - Size: **1,549,041,664 bytes** (1.44 GiB)
  - SHA-256: `c1ae2b244c9bba4bcd703f0a8fb56d8d837a60d23ec68d7c2d3dbe610d315cc0`
  - Verified against the release `SHA256SUMS`.
- **Host / QEMU:** Ubuntu 24.04 container, 2 vCPUs, 7.8 GiB RAM, no root.
  QEMU 8.2.2 (Debian `1:8.2.2+ds-0ubuntu1.20`) extracted locally from Ubuntu
  `.deb` packages; KVM with `-machine q35 -accel kvm -cpu host -m 4096 -smp 2
  -vga std -display none -nic none -cdrom <iso> -boot d -no-reboot`, HMP
  monitor socket, no disk attached, no NIC. Screenshots are raw QEMU HMP
  `screendump` framebuffer captures at 1280x800, converted from PPM to PNG.
- **Timing:** full VM started 05:01:53 UTC and the live desktop was captured at
  05:03:33 UTC (~100 s, including the boot-menu countdown). Lite VM started
  05:10:26 UTC and its live desktop was captured at 05:12:11 UTC (~105 s).

## Full image screenshots

- `halcora-2026.12.30-final-first-run.png` — **first live desktop**. Halcora's
  **"Welcome to Halcora — Start with the Windows-style layout?"** dialog is in
  front, with **no KDE Welcome Center** anywhere over it or open in front. The
  pre-layout desktop still shows the stock KDE wallpaper because no layout has
  been chosen yet; the taskbar is the default Plasma panel at this point.
- `halcora-2026.12.30-final-misans.png` — after choosing **Windows**: the MiSans
  Yes/No dialog is in front of the desktop. Behind it, the Windows layout has
  already applied: **Halcora wallpaper** (pale blue/white Halcora artwork, not
  the stock KDE flower) and a light Windows-style taskbar.
- `halcora-2026.12.30-final-windows-desktop.png` — after choosing **No** to
  MiSans: the full Windows-style desktop with the **Halcora wallpaper**, light
  taskbar, blue four-square Start button, and HyperOS-light shell colours.
- `halcora-2026.12.30-final-config.png` — Konsole output from the live desktop:
  - `cat /etc/os-release`: `NAME="Halcora"`, `PRETTY_NAME="Halcora (prealpha)"`,
    `ID=halcora`, `IMAGE_ID=halcora-full`, `IMAGE_VERSION=2026.12.30`.
  - `kreadconfig6 --file kdeglobals --group KDE --key widgetStyle` →
    `kvantum`.
  - `kreadconfig6 --file kdeglobals --group General --key ColorScheme` →
    `HalcoraHyperOSLight`.
  - `kreadconfig6 --file plasmarc --group Theme --key name` →
    `HalcoraHyperOS`.
  - `grep -E "Image|SlidePaths"
    /home/live/.config/plasma-org.kde.plasma.desktop-appletsrc` →
    `Image=file:///usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`
    and `SlidePaths=/usr/share/plasma/wallpapers,/usr/share/wallpapers`; no
    `/home/vince` path remains.
  - `cat /etc/locale.conf` → `LANG=C.UTF-8`.
  - No Qt locale warning appears on any command.
- `halcora-2026.12.30-final-locale.png` — `locale` shows `LANG=C.UTF-8` and
  `LC_*="C.UTF-8"`, with no locale warning.
- `halcora-2026.12.30-final-dolphin.png` — Dolphin opened from the launcher on
  the Halcora desktop; Qt/Kvantum-styled application window (dark Aurorae
  titlebar, light widgets) over the Halcora wallpaper.

## Lite image screenshots

- `halcora-2026.12.30-final-lite-first-run.png` — lite image's **first live
  desktop**: Halcora's first-run dialog in front with **no KDE Welcome Center**
  covering it (stock KDE wallpaper before layout selection).
- `halcora-2026.12.30-final-lite-desktop.png` — lite image after choosing
  **Windows** and **No** to MiSans: Halcora wallpaper and the Windows-style
  light taskbar, matching the full image's shell.

## Proven

- Both the full and lite 2026.12.30 images built from `86c91e3` boot in BIOS
  mode under QEMU/KVM to live Plasma 6 Wayland desktops.
- The pre-seeded `~/.config/plasma-welcomerc` stops KDE Welcome Center from
  auto-opening: on first live login the Halcora first-run dialog is the front
  window (screenshot above), with no Welcome Center covering it.
- The Windows layout now selects the **Halcora wallpaper** from
  `/usr/share/wallpapers/Halcora/contents/images/halcora-light.svg`; the
  desktop config no longer contains the upstream `/home/vince/...` path, and
  the stock KDE flower wallpaper is gone after the layout is applied.
- Branding is active (`NAME="Halcora"`, `ID=halcora`, `IMAGE_ID=halcora-full`,
  `IMAGE_VERSION=2026.12.30`), Kvantum is the Qt widget style
  (`widgetStyle=kvantum`), the HalcoraHyperOS Light colour scheme and
  HalcoraHyperOS Plasma style are selected, and Qt apps launch.
- The locale is `C.UTF-8` (`LANG=C.UTF-8`), `locale` reports UTF-8 values, and
  the previous Qt locale warnings are gone.

## Not proven / still untested

- The installer (`halcora-install`) was not started; no disk was attached and
  no install or installed-system reboot was attempted.
- UEFI/OVMF boot was not tested (BIOS/syslinux path only); no network
  (`-nic none`), sound, or real hardware was tested.
- The macOS layout was not applied or tested; only the Windows layout was
  chosen in both boots. Its layout remains selected through the same
  `halcora-layout` wallpaper command, but that path was not exercised here.
- Discover and the featured store listing were not opened.
- The Plasma style recolour remains partial by design; visual inspection here
  shows the HyperOS light shell, not a pixel-level audit of all style assets.
- KDE Welcome Center remains installed and can still be launched by hand; it
  was not opened in this boot.
- Temporary files in `/tmp` (the two ISOs, extracted QEMU, logs) were removed
  after this report; only these screenshots and this note remain in the tree.
