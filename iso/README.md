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
  squashfs.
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
ten packages to the image list:

    halcora-theme-hyperos      halcora-defaults
    halcora-first-run          halcora-migrate
    halcora-icons-fluent       halcora-icons-whitesur
    halcora-cursors-whitesur   halcora-lookandfeel-win
    halcora-lookandfeel-macos  halcora-layout

`halcora-branding` is deliberately not in the image: it would replace
`/etc/os-release` and ship wallpapers and placeholder branding before the first
boot test. Without `HALCORA_REPO` the image builds with stock Plasma and no
Halcora packages at all. CI sets it now: the last ISO build (2026-12-27, run 16,
commit `e13c4f4`) built both tiers and all packages successfully.

Nothing can be built or tested on the user's device, so **CI is the only real
build host and the only real test loop.** An ISO that has not been through the
workflow has not been built. No ISO has been booted by anyone.

## Releases

Every green ISO build on `main` publishes a GitHub release tagged `prealpha`,
marked as a pre-release, carrying `halcora-full-*.iso`, `halcora-lite-*.iso` and
`SHA256SUMS`. It is replaced on each successful build rather than accumulating
versions, because a version number on an image nobody has booted would claim
more than it has earned. The release job now deletes stale `.iso` assets before
uploading; the `prealpha` release still listed ISOs from the November builds as
of 2026-12-30 until the next ISO build runs.

GitHub caps a release asset at 2 GiB. The workflow measures each ISO and fails
with a plain message rather than letting the upload fail as an opaque 422. The
2026.12.27 full image is 1,990,328,320 bytes (1.85 GiB), about 150 MiB under
the cap; the lite image is 1,547,599,872 bytes (1.44 GiB).

## Two tiers

The profile is the same for both; they differ only in the package list, and the
tier names the image, so both can sit on one release.

- **`packages-full.x86_64`** — a desktop: 8 GB of RAM or more, four cores, a
  discrete GPU or a recent integrated one. Plasma (`plasma-meta`), KDE
  applications (Dolphin, Kate, Ark, Gwenview, Okular, KCalc, Konsole), Discover
  with Flatpak, Firefox, printing (CUPS), Bluetooth (BlueZ), Noto emoji fonts
  and the JACK layer.
- **`packages-lite.x86_64`** — a budget laptop: 4 GB, two cores, integrated
  graphics. The same Plasma desktop, theme, layouts and installer, without
  Discover, Flatpak, Firefox, CUPS, BlueZ, the extra KDE apps (Gwenview, Okular,
  KCalc), Noto emoji and JACK. Dolphin, Kate, Ark and Konsole remain. Each
  removal is a real loss; the file lists them and says why.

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
- The ten Halcora packages listed above: HyperOS colour schemes, window
  decoration, Kvantum config and Plasma style recolour, icons, cursors, both
  layouts, the layout switcher, the first-run dialog, the new-account defaults
  and the importer. At the first live login, `halcora-first-run` asks: Windows
  layout or macOS layout? (The Kvantum application itself is not in either
  package list; the theme's Kvantum config is installed for when it is.)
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

1. **Nothing has been booted.** No step in this image has run on real hardware
   or in a VM yet: not SDDM autologin, not the sysusers live account, not the
   first-run dialog, not `halcora-install`, not the theme packages. CI success
   means the image built, nothing more.
2. **The installer is text prompts in a terminal.** It erases the named disk
   after the user types the name again. It is erase-disk only and has never
   completed an install. A graphical installer is a later job.
3. **No NVIDIA driver in the image.** The live session uses nouveau; the second
   UEFI boot entry only blacklists nouveau (ADR-8, ADR-16). No driver is
   installed at install time.
4. **No install-alongside.** A test machine holding another operating system is
   at risk from a careless disk name.
5. **The Plasma style recolour can silently skip.** `halcora-theme-hyperos`
   decompresses Fluent's `.svgz` files, remaps its guessed colour literals, and
   skips the style (with a build-log note) if nothing matched. That note is the
   first thing to look for in a package build log.
6. **`halcora-branding` is not in the image.** Wallpapers, the `/etc/os-release`
   override and the placeholder branding files are packaged but excluded from
   the image list.
7. **The lite tier has no browser and no store** until the user installs one.
