# iso

The live image, built by `build.sh` in CI.

## The shape of it

The profile is a **delta over archiso's own `releng` profile**, not a vendored
copy of it. `build.sh` copies whatever `releng` ships with the installed
`archiso` package, then overlays only what we change:

- `profile/profiledef.sh` — naming, boot modes and `file_permissions`. Mirrors
  upstream with the minimum possible divergence.
- `profile/packages-full.x86_64` and `profile/packages-lite.x86_64` — the two
  package sets. The chosen list becomes the image's package list, and it is also
  the installed system's package set, because `halcora-install` unpacks the live
  squashfs. Both lists now include `kvantum`.
- `overlay/` — everything added to the live root: the `live` account
  (`sysusers.d`), SDDM autologin, the logind drop-in, the polkit rule, the
  installer launcher and the installer itself, the live user's `kdeglobals` and
  first-run autostart entry, and the **Install Halcora** desktop entry.
- `build.sh` — profile assembly, service symlinks, the NVIDIA UEFI boot entry,
  the optional local `[halcora]` repository, and `mkarchiso`.

Projects that vendor the whole profile have to pin an archiso version and go
stale when Arch moves. Tracking it means an archiso upgrade cannot leave us with
a dead mkinitcpio hook path.

## Build

Locally, on Arch, as root:

    sudo pacman -S archiso
    sudo bash ./iso/build.sh
    sudo TIER=lite bash ./iso/build.sh     # full is the default

It is invoked through `bash` rather than executed directly, because the
executable bit does not survive every checkout — that mismatch was the
workflow's first failure (exit 126).

In CI, `.github/workflows/iso.yml` does the same thing in a privileged Arch
container, twice in parallel (one job per tier). Before the image build it runs
`packages/build.sh` as an unprivileged `builder` user to build all eleven Halcora
packages into `/tmp/halcora-repo`, then passes that directory as `HALCORA_REPO`.

The Halcora packages are not in the Arch repositories. With `HALCORA_REPO` set,
`build.sh` adds a `[halcora]` repository to the profile's `pacman.conf` (build
time only; it is not added to the installed system's `pacman.conf`) and appends
all eleven packages to the image list:

    halcora-theme-hyperos      halcora-defaults
    halcora-first-run          halcora-migrate
    halcora-icons-fluent       halcora-icons-whitesur
    halcora-cursors-whitesur   halcora-lookandfeel-win
    halcora-lookandfeel-macos  halcora-layout
    halcora-branding

`halcora-branding` is included now: it installs `/etc/os-release`, the two
vector wallpapers (also packed as a Plasma wallpaper package) and the store
listing. Without `HALCORA_REPO` the image builds with stock Plasma and no Halcora
packages at all. CI sets it now: the last ISO build (2026-12-30, run on
`3657967`) built both tiers and all packages successfully. The first image to
boot (also 2026-12-30, `3657967`) was built before branding and Kvantum were
added, and is the subject of `docs/boot-proof/`.

Nothing can be built or tested on the user's device, so **CI is the real build
host**. An ISO that has not been through the workflow has not been built. One
image has been booted: the full 2026.12.30 ISO in QEMU/KVM, to the live desktop
and Windows layout. The rebuilt image from this commit has not been booted yet.

## Releases

Every green ISO build on `main` publishes a GitHub release tagged `prealpha`,
marked as a pre-release, carrying `halcora-full-*.iso`, `halcora-lite-*.iso` and
`SHA256SUMS`. It is replaced on each successful build rather than accumulating
versions. The release job deletes stale `.iso` assets before uploading; the
November ISOs are gone, and the release now carries only the current pair,
`Halcora.exe` and `SHA256SUMS`.

GitHub caps a release asset at 2 GiB. The workflow measures each ISO and fails
with a plain message rather than letting the upload fail as an opaque 422. The
booted 2026.12.30 pair is: full `halcora-full-2026.12.30-x86_64.iso` —
1,990,328,320 bytes (1.85 GiB), SHA-256
`14cbc9a140c9471c3e042a20d93279b37d463a202abaccf366b8cae2cdc3227f`, about
150 MiB under the cap; lite `halcora-lite-2026.12.30-x86_64.iso` —
1,547,599,872 bytes (1.44 GiB), SHA-256
`070bfc646912828fa122dc44a5892d1501e6ae716d4790ed358aa9cc75faa366`. The next
build adds `kvantum` and `halcora-branding`, so CI must measure the full image
again.

## Two tiers

The profile is the same for both; they differ only in the package list, and the
tier names the image, so both can sit on one release.

- **`packages-full.x86_64`** — a desktop: 8 GB of RAM or more, four cores, a
  discrete GPU or a recent integrated one. Plasma (`plasma-meta`), KDE
  applications (Dolphin, Kate, Ark, Gwenview, Okular, KCalc, Konsole), Discover
  with Flatpak, Firefox, printing (CUPS), Bluetooth (BlueZ), Noto emoji fonts
  and the JACK layer.
- **`packages-lite.x86_64`** — a budget laptop: 4 GB, two cores, integrated
  graphics. The same Plasma desktop, theme, layouts, Kvantum and installer,
  without Discover, Flatpak, Firefox, CUPS, BlueZ, the extra KDE apps (Gwenview,
  Okular, KCalc), Noto emoji and JACK. Dolphin, Kate, Ark and Konsole remain.
  Each removal is a real loss; the file lists them and says why.

Three tiers were asked for. The third — "runs in HTML on a Chromebook or a
phone" — is not an image and cannot be: a browser cannot boot an ISO. What
exists instead is `index.html`, which mirrors the sizing rule and shows which
tier a machine would get. It is a preview of a decision, not of the system.

## What is in the image

- Plasma 6 on **Wayland**, SDDM autologin to a `live` account (`Session=plasma`),
  NetworkManager for wired and wireless. `systemd-networkd` is disabled and its
  link configs are removed so the two cannot fight over a link.
- Firefox, Dolphin, Kate, Ark, Gwenview, Okular, KCalc and Konsole in the full
  tier; the lite tier keeps Dolphin, Kate, Ark and Konsole and drops Discover,
  Flatpak, Firefox, printing and Bluetooth.
- **Kvantum** in both tiers. Both layouts select the light Kvantum widget style,
  and `halcora-theme-hyperos` selects the `HalcoraHyperOS` theme through
  `/etc/xdg/Kvantum/kvantum.kvconfig`. The theme ships recoloured light and dark
  Kvantum configs and SVGs.
- All eleven Halcora packages: HyperOS colour schemes, window decoration,
  Kvantum theme and partial Plasma style recolour, icons, cursors, both layouts,
  the layout switcher, the first-run dialog, the new-account defaults, the
  importer and branding. `halcora-branding` installs `/etc/os-release`, two
  vector wallpapers (loose SVGs plus a Plasma wallpaper package), placeholder
  Calamares artwork and the store listing (`/usr/share/halcora/featured.json`
  plus `/usr/share/discover/featuredurlrc`). archiso appends `IMAGE_ID` and
  `IMAGE_VERSION` to the branding `/etc/os-release` at build time; this has not
  been checked in a reboot with branding yet.
- Both layouts use `scripts/rewrite-lookandfeel-defaults`, which rewrites only
  the `name=` key under `[plasmarc][Theme]` and leaves other `name=` lines alone.
- The Plasma style recolour map was verified against the pinned Fluent-kde tree
  (not a CI log): 79 of 120 `.svgz` files match and the accent changes in 69.
  It is partial: 41 files are untouched and Breeze base colours remain. The build
  fails if the accent matches zero files. The booted image had the old map.
- `halcora-install`, Halcora's own shell-script installer, started from
  **Install Halcora** in a Konsole window through pkexec. It asks for a disk and
  confirmation, partitions and formats it, unpacks the squashfs, creates the
  user, installs GRUB for UEFI or BIOS, and removes the live-session leftovers.
  A polkit rule lets the passwordless `live` account run exactly that script.
- Two UEFI boot entries: releng's default and a copy with
  `module_blacklist=nouveau,nouveau_drm nouveau.modeset=0` (ADR-8). The second
  boots the same kernel with the same absent proprietary driver; it is the entry
  point for the NVIDIA work, not the work.

## Known gaps

1. **Only the pre-fix image booted, and only in QEMU/KVM.** The full 2026.12.30
   ISO reached the live Plasma 6 Wayland desktop in about 85 seconds, showed the
   first-run dialog and applied the Windows layout. The installer was not run.
   UEFI, the lite image, the macOS layout, network, sound and real hardware are
   untested, and the rebuilt image with branding, Kvantum and the new theme
   rewrites has not been booted.
2. **KDE's Welcome Center covers Halcora's first-run dialog.** It opened in
   front of the dialog on the first boot. A new user must close it to see
   Halcora's question. Not fixed yet.
3. **The desktop background was plain white after the Windows layout applied.**
   The booted image predated `halcora-branding`. The rebuilt image adds
   wallpapers, but automatic wallpaper selection after a layout switch is not
   verified. The wallpaper package metadata is also unverified.
4. **The installer is text prompts in a terminal.** It erases the named disk
   after the user types the name again. It is erase-disk only and has never
   completed or started an install. A graphical installer is a later job.
5. **No NVIDIA driver in the image.** The live session uses nouveau; the second
   UEFI boot entry only blacklists nouveau (ADR-8, ADR-16). No driver is
   installed at install time.
6. **No install-alongside.** A test machine holding another operating system is
   at risk from a careless disk name.
7. **The Plasma style recolour is partial.** Breeze base colours and 41
   untouched `.svgz` files remain. Kvantum's SVG shapes are still Fluent's.
   Neither the Kvantum theme nor the recolour has been checked on screen yet.
8. **The store listing has not been loaded in Discover.** The path is now the
   one Discover reads, but it is untested, and the lite tier has no Discover.
9. **The lite tier has no browser and no store** until the user installs one.
