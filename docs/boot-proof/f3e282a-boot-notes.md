# Rebuilt image boot notes — 2026.12.30, built from f3e282a

Second real QEMU/KVM boot, testing the image rebuilt after `f3e282a` added
`halcora-branding`, Kvantum and the theme fixes.

- **Workflow:** ISO run [52673352353](https://github.com/Ron-warrior/halcora/actions/runs/52673352353)
  on `f3e282a`, completed **success** (both tiers). Release body updated to
  `Built from f3e282ac4a3745fdf7514ddad672aac1f88c0e56.`
- **ISO:** `halcora-full-2026.12.30-x86_64.iso`
  - Size: **1,992,196,096 bytes** (1.86 GiB)
  - SHA-256: `ecbd766506b860a616b05b81da40925f40f5d7c9837f46e20d44375fa1c68bcd`
  - Verified against the release `SHA256SUMS`.
- **Lite asset (not booted):** `halcora-lite-2026.12.30-x86_64.iso`,
  1,549,041,664 bytes, SHA-256
  `b2ad71a10c5de0769c7f2d5974ea32a2d51019672df7f9b1d8109ee5e9007334`.
- **QEMU:** 8.2.2 (Ubuntu package extracted locally), KVM, `-machine q35 -accel
  kvm -cpu host -m 4096 -smp 2 -vga std -display none -nic none -cdrom <iso>
  -boot d -no-reboot`, HMP monitor socket. No disk, no NIC.
- **Timing:** started 04:15:24 UTC; live desktop visible at 04:17:22 UTC (~118 s,
  including the 7 s boot-menu timeout).

## Screenshots (all raw QEMU screendump captures, 1280x800)

- `halcora-2026.12.30-rebuild-welcome-center.png` — first live desktop. KDE's
  Welcome Center is in front and says **"Welcome to the Halcora operating
  system running KDE Plasma!"**, proving the branding `/etc/os-release` is in
  effect. It still covers Halcora's first-run dialog. **Welcome Center bug not
  fixed in this image.**
- `halcora-2026.12.30-rebuild-first-run.png` — after closing Welcome Center:
  "Welcome to Halcora — Start with the Windows-style layout?".
- `halcora-2026.12.30-rebuild-misans.png` — MiSans Yes/No dialog.
- `halcora-2026.12.30-rebuild-windows-desktop.png` — after choosing Windows and
  No. The Windows taskbar and Start button applied, but the background is the
  **stock KDE flower wallpaper, not a Halcora wallpaper**.
- `halcora-2026.12.30-rebuild-os-release.png` — Konsole output of
  `cat /etc/os-release`: `NAME="Halcora"`, `PRETTY_NAME="Halcora (prealpha)"`,
  `ID=halcora`, `IMAGE_ID=halcora-full`, `IMAGE_VERSION=2026.12.30`.
- `halcora-2026.12.30-rebuild-theme-config.png` — `kreadconfig6` output:
  - `[KDE] widgetStyle` = `kvantum`
  - `[General] ColorScheme` = `HalcoraHyperOSLight`
  - `[Theme] name` (plasmarc) = `HalcoraHyperOS`
- `halcora-2026.12.30-rebuild-theme-files.png` — `ls /usr/share/wallpapers`
  shows `Halcora` (also `Fluent`, `WhiteSur*`); `ls /usr/share/Kvantum` shows
  `HalcoraHyperOS` (plus `Fluent`).
- `halcora-2026.12.30-rebuild-wallpaper-config.png` — **wallpaper bug**:
  `Image=file:///home/vince/.local/share/wallpapers/Fluent/contents/images/1920x1080.jpg`
  in `plasma-org.kde.plasma.desktop-appletsrc`. That path is an upstream
  developer's home directory and does not exist, so Plasma falls back to the
  stock wallpaper. The Fluent look-and-feel defaults leak it into the layout.
- `halcora-2026.12.30-rebuild-dolphin-kvantum.png` — Dolphin window for Qt
  widget styling.
- `halcora-2026.12.30-rebuild-systemsettings-kvantum.png` — System Settings
  window for Qt widget styling.
- `halcora-2026.12.30-rebuild-welcome-config-locale.png` — diagnostics:
  `/home/live/.config/plasma-welcomerc` contains `[General]
  LastSeenVersion=6.8.4`; `/etc/locale.conf` contains `LANG=en_US.UTF-8`, yet
  Qt apps warn that the locale is `C` / `ANSI_X3.4-1968` (the locale was not
  generated in the image).

## Other observations

- The new artwork is in the image (`/usr/share/wallpapers/Halcora` exists), and
  the Kvantum theme and palette settings are active, but the **Halcora wallpaper
  is not selected** and the HyperOS palette is only partly visible in the
  screenshots. This image does not prove the Halcora wallpaper on first login.
- qreadconfig6 outputs trigger a Qt locale warning on every call because
  `en_US.UTF-8` is not generated; only `C`/`C.UTF-8` are available.
- The installer was not started; no disk was attached; network was disabled.
- QEMU was stopped with the monitor `quit` command. Large temporary files were
  removed from `/tmp/halcora-boot2`.
