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

`build.sh` and `.github/workflows/iso.yml` call the shared
[os-kit](https://github.com/Ron-warrior/os-kit) through `scripts/os-kit.sh`,
pinned at commit `452a2cd53f703cb81e698cb9960cc47063ae8575`. The kit's
`bin/iso-check.py` checks each built image (`--require-boot`),
`bin/release-sums.sh` writes `SHA256SUMS`, `bin/release-check.sh` verifies
the release folder before anything is published, and `bin/qemu-boot.py`
boots the real live ISO in the `live-proof` job for full/lite on BIOS and
UEFI/OVMF. That job waits for `HALCORA_LIVE_READY` from the live desktop and
uploads `live.log` and `live-desktop.png` as artifacts.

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
packages at all. CI sets it: every ISO run builds the packages and both tiers
from the same commit.

Nothing can be built or tested on the user's device, so **CI is the real build
host**. An ISO that has not been through the workflow has not been built. The
boot and install evidence, with image sizes and SHA-256 hashes, is in
`docs/boot-proof/README.md`; a build not recorded there has not been booted.

## Releases

Every green ISO build on `main` publishes a GitHub release tagged `prealpha`,
marked as a pre-release, carrying `halcora-full-*.iso`, `halcora-lite-*.iso` and
`SHA256SUMS`. It is replaced on each successful build rather than accumulating
versions. The release job deletes stale `.iso` assets before uploading; the
November ISOs are gone, and the release now carries only the current pair,
`Halcora.exe` and `SHA256SUMS`.

GitHub caps a release asset at 2 GiB. The workflow measures each ISO and fails
with a plain message rather than letting the upload fail as an opaque 422. The
sizes and SHA-256 hashes of the images that were booted, and of the installer
test, are in `docs/boot-proof/README.md`.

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
  `IMAGE_VERSION` to the branding `/etc/os-release` at build time; the installed
  system from `e4c51f7` reported `NAME="Halcora"`, `IMAGE_ID=halcora-full` and
  `IMAGE_VERSION=2026.12.30`.
- Both layouts use `scripts/rewrite-lookandfeel-defaults`, which rewrites only
  the `name=` key under `[plasmarc][Theme]` and leaves other `name=` lines alone.
- The Plasma style recolour map was verified against the pinned Fluent-kde tree
  (not a CI log): 79 of 120 `.svgz` files match and the accent changes in 69.
  It is partial: 41 files are untouched and Breeze base colours remain. The build
  fails if the accent matches zero files. The booted image had the old map.
- `halcora-install`, Halcora's own shell-script installer, started from
  **Install Halcora** in a Konsole window through pkexec. It asks for a disk and
  confirmation, partitions and formats it, unpacks the squashfs, creates the
  user, copies the kernel into `/boot` and builds a normal initramfs, copies the
  live account's `~/.config` into the new account so the chosen layout, Kvantum
  style and wallpaper persist, removes the live-session leftovers, generates a
  fresh `/etc/machine-id` in the target, masks systemd-networkd (NetworkManager
  owns the network) so systemd's preset policy cannot re-enable it on first
  boot, and installs GRUB for UEFI or BIOS. A polkit rule lets the passwordless
  `live` account run exactly that script.
- Two UEFI boot entries: releng's default and a copy with
  `module_blacklist=nouveau,nouveau_drm nouveau.modeset=0` (ADR-8). The second
  boots the same kernel with the same absent proprietary driver; it is the entry
  point for the NVIDIA work, not the work.

## Known gaps

1. **Only QEMU/KVM is tested, and most of the system is still untested.**
   The 2026.12.30 full ISO from `e4c51f7` installed on BIOS and rebooted to the
   installed Plasma 6 Wayland desktop; the first install run on `86c91e3`
   produced an unbootable disk (`/boot` was empty and `grub.cfg` had no Linux
   entry) and `e4c51f7` fixed it. This build adds the fresh machine ID and the
   networkd masks so the first installed boot no longer leaves
   `systemd-networkd-wait-online.service` failed. `docs/boot-proof/README.md`
   holds the evidence for every boot and install and lists what is still
   unverified; real hardware, the macOS layout, network, sound and the other
   items below remain untested unless that report says otherwise.
2. **KDE's Welcome Center was fixed in `86c91e3`.** The pre-seeded
   `plasma-welcomerc` stops it auto-opening over Halcora's first-run dialog; the
   live boot screenshots in `docs/boot-proof/` show the Halcora dialog in front.
   Manual launch of Welcome Center is untested.
3. **The Windows-layout wallpaper was fixed in `86c91e3`.** The Fluent layout's
   `/home/vince` path is rewritten to the Halcora wallpaper and `halcora-layout`
   applies it explicitly. The wallpaper picker metadata is unverified.
4. **The installer is text prompts in a terminal.** It erases the named disk
   after the user types the name again. It is erase-disk only; install-alongside
   is not planned yet. A graphical installer is a later job.
5. **No NVIDIA driver in the image.** The live session uses nouveau; the second
   UEFI boot entry only blacklists nouveau (ADR-8, ADR-16). No driver is
   installed at install time.
6. **No install-alongside.** A test machine holding another operating system is
   at risk from a careless disk name.
7. **The Plasma style recolour is partial.** Breeze base colours and 41
   untouched `.svgz` files remain. Kvantum's SVG shapes are still Fluent's.
   The Windows layout with Kvantum and the HyperOS-light shell was captured in
   QEMU, but this is not a pixel-level audit of the recolour.
8. **The store listing has not been loaded in Discover.** The path is now the
   one Discover reads, but it is untested, and the lite tier has no Discover.
9. **The lite tier has no browser and no store** until the user installs one.
