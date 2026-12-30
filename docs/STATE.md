# State

**The single file that answers "where are we?".** Verified facts only, with the
date and commit they were verified at. Update this at the end of every session.

If you are an agent reading this and the numbers look stale, re-verify them with
the commands in `docs/HANDOFF.md` before trusting them.

    Last verified: 2026-12-30
    Commit:        cff563d plus the 2026-12-30 polish commit
    Last green ISO: run 16, 2026-12-27, workflow_dispatch on e13c4f4
    Last green Check: run 74, 2026-12-27, e13c4f4
    Last green Windows app: run 44613860029, 2026-11-19, 5d2c5d1
    Verified by:   GitHub Actions API, releases API, repository files
    Booted by anyone: NO
    Install completed by anyone: NO

---

## What actually exists

- **Repository**: https://github.com/Ron-warrior/halcora — public, GPL-3.0-or-later,
  default branch `main`. Project site: https://ron-warrior.github.io/halcora/
  (GitHub Pages' built-in builder serves `index.html` from `main`; the live page
  matched `index.html` byte for byte on 2026-12-30).
- **Eleven packages** in `packages/`, all built by the `ISO` workflow in CI on
  2026-12-27 (run 16, commit `e13c4f4`), never booted or tried on a desktop:
  - `halcora-lookandfeel-win` wraps Fluent-kde at `44794f2`;
    `halcora-lookandfeel-macos` wraps WhiteSur-kde at `cf4df59`. Each renames its
    Global Theme to `org.halcora.lookandfeel.win` / `.macos`, strips the palette
    and cursor lines from `contents/defaults`, points the desktop theme at
    `HalcoraHyperOS`, and depends on its icon theme and `halcora-theme-hyperos`.
  - `halcora-icons-fluent`, `halcora-icons-whitesur` (passes `-p` so the Apple
    logo never ships) and `halcora-cursors-whitesur` (the only package that
    compiles anything: `rsvg-convert` + `xcursorgen`).
  - `halcora-theme-hyperos` ships two hand-authored colour schemes, an Aurorae
    decoration recoloured from Fluent literals, a Kvantum config recoloured from
    `GeneralColors`, and a self-verifying Plasma style recolour of Fluent's
    `.svgz` files (skipped with a build-log note if nothing matched). Its
    Kvantum `.svg` shapes are still Fluent's.
  - `halcora-defaults` writes `/etc/skel/.config/kdeglobals` (HyperOS light
    scheme, double-click).
  - `halcora-layout` installs `scripts/halcora-layout` to `/usr/bin` and depends
    on both layouts, `plasma-workspace` and `qt6-tools`.
  - `halcora-first-run` asks one question at first login (Windows or macOS
    layout), then offers Xiaomi's MiSans page; writes its marker first.
  - `halcora-migrate` copies a Windows profile's six user folders, read-only,
    refusing a dirty volume (ADR-10). Never run; command line only.
  - `halcora-branding` has `os-release`, Calamares branding with a placeholder
    mark, two authored SVG wallpapers, and the store's featured listing.
    **Not in the image** (deliberately: it would replace `/etc/os-release`).
- **The image** (`iso/build.sh`, `iso/profile/`, `iso/overlay/`):
  - Built by `iso.yml` from a delta over archiso's `releng` profile, with ten
    Halcora packages built from the same commit and passed in through
    `HALCORA_REPO` (branding excluded).
  - `packages-full.x86_64` and `packages-lite.x86_64` select the tier. Full:
    `plasma-meta`, KDE apps (Dolphin, Kate, Ark, Gwenview, Okular, KCalc,
    Konsole), Firefox, Flatpak/Discover, CUPS, BlueZ, Noto emoji, JACK. Lite:
    `plasma-desktop`/`plasma-workspace`/`kwin` plus Dolphin, Kate, Ark, Konsole
    and the desktop basics; no Discover, Flatpak, Firefox, CUPS, BlueZ, extra
    KDE apps.
  - SDDM autologin to a `live` account (`sysusers.d`), `Session=plasma`
    (Wayland), NetworkManager. The live `/home/live` carries the HyperOS
    `kdeglobals` and the first-run autostart entry.
  - `halcora-install` (bash, executable) replaces Calamares (ADR-17): asks for a
    disk and typed confirmation, partitions UEFI (ESP + root) or BIOS (single
    partition), unpacks the squashfs, creates the user, installs GRUB, removes
    live-session leftovers. Launched through `halcora-installer` in a Konsole
    window under pkexec, allowed by the polkit rule.
  - Two UEFI boot entries: default on nouveau, and a copy with
    `module_blacklist=nouveau,nouveau_drm nouveau.modeset=0` (ADR-8).
  - `Check` workflow (`check.yml`) validates package names against the Arch
    repos, duplicates, lite shorter than full, shell/PKGBUILD syntax, layout ids,
    colour schemes, palette rule, JSON/SVG, featured listing, package/image list
    agreement, decoration name, `install_dir` vs the installer, and that
    Calamares has not crept back into `iso/`. Green at `e13c4f4`.
- **A downloadable ISO**, published as a moving `prealpha` pre-release:
  - Built from `e13c4f4`, published 2026-12-27 (run 16, both tiers).
  - Assets: `halcora-full-2026.12.27-x86_64.iso` — 1,990,328,320 bytes
    (1.85 GiB), SHA-256
    `c73899eff8c0f36bc63fbfe6e1a2d7073543595bdfc4926e2cfb5dcd7c61e03c`;
    `halcora-lite-2026.12.27-x86_64.iso` — 1,547,599,872 bytes (1.44 GiB),
    SHA-256
    `3022122acd89178e3df7030abb308c056fed704801ce47b6b2a3a3efc613909e`;
    `Halcora.exe` (65,877,759 bytes, built 2026-11-19 from `5d2c5d1`); and
    `SHA256SUMS`.
  - **Stale assets:** the same release still lists five older ISOs from
    2026-11-18/19/20 (`halcora-2026.11.18`, `halcora-full/lite-2026.11.19`,
    `halcora-full/lite-2026.11.20`). The release job in `iso.yml` now deletes
    stale `.iso` assets on each publish; they will disappear on the next green
    ISO build. They were not deleted by hand (no API credentials in this
    session).
- **Windows launcher** (`windows/Halcora.Launcher/`, C# WinForms, .NET 8,
  self-contained single file):
  - CI builds `Halcora.exe`, runs `--self-test`, and attaches it to `prealpha`
    with `gh release upload --clobber`. Last green 2026-11-19.
  - Sizing computed at launch: `vm = available - max(1 GB, total/16)`, capped at
    75% of total, floored at 512 MB (tight below 2 GB), rounded to 256 MB;
    `vmCpus = clamp(logical - 2, 1, 8)`, one fewer at >=50% CPU load. Tier:
    full at >=8 GB and >=4 cores, else lite.
  - Sparse qcow2 disk with a 64 GB ceiling, `discard=unmap`. QEMU installed via
    `winget` (`SoftwareFreedomConservancy.QEMU`) if missing; falls back to
    https://qemu.weilnetz.de/w64/.
  - **Never double-clicked on Windows.** Self-test is the only execution.
  - `windows/Halcora-VM.ps1` is the PowerShell fallback; `Halcora.cmd` was
    deleted earlier.
- **Project site** `index.html`: browser preview (v86, 32-bit Buildroot Linux
  from jsDelivr) plus the sizing-rule mirror with five self-check cases. The v86
  boot and 5/5 checks were verified by the web inspector on 2026-11-19; the tier
  wording was corrected on 2026-12-30 (removed disk figures and a "you can
  disagree" claim the Windows app does not implement). Not Halcora in a browser.
- **Existing Plasma install**: `packages/install-existing-plasma.sh` builds and
  installs the seven desktop-facing packages on an existing Arch + KDE Plasma 6
  system. CI builds those packages, but **the script itself has never run**.

## What has never happened

Everything below is genuinely untested, not "probably fine":

- The ISO has **never been booted**, on hardware or in a VM.
- The installer has **never completed an install** (it has never started).
- `halcora-first-run` has **never shown its dialog**.
- The theme packages have **never been applied on a real Plasma desktop**.
- The live account (`sysusers.d`) has **never been created at boot**.
- NetworkManager has **never come up** in the live session.
- The installed system has **never rebooted**.
- `Halcora.exe` has **never been opened** by a person; `Halcora-VM.ps1` never run.
- `halcora-migrate` has **never run** against an NTFS volume.

## The blocker

**Two things, both needing a person, not an agent.**

1. **Boot the ISO.** No agent can do this, and nothing else can be learned until
   it happens. `docs/TESTING.md` is the protocol.
2. **Try the theme packages** on an existing Arch + KDE Plasma 6 desktop with
   `packages/install-existing-plasma.sh`. That is the quickest way to learn
   whether the recoloured layouts look right.

Until those happen, the only safe work is documentation, CI and careful fixes.
Everything else risks turning an unverified tree into a larger unverified tree.

## Live hazards, with numbers

- **2 GiB release limit.** Full ISO: 1,990,328,320 bytes against 2,147,483,648:
  **157,155,328 bytes (149.9 MiB) headroom**. Lite: 1,547,599,872 bytes.
  `iso.yml` measures each ISO and fails with a readable message rather than an
  opaque 422. Check the full image's size before adding packages.
- **`install_dir` coupling.** `iso/profile/profiledef.sh` sets
  `install_dir="halcora"`, and `iso/overlay/usr/local/bin/halcora-install`
  hard-codes `/run/archiso/bootmnt/halcora/x86_64/airootfs.sfs`. A CI check fails
  when they disagree.
- **Erase-disk only.** `halcora-install` wipes the disk the user names. A test
  machine holding another OS is at risk.
- **No NVIDIA path.** The live session uses nouveau. The RTX 2060 target machine
  will not have the proprietary driver (ADR-16).
- **Plasma style map unverified.** If no Fluent `.svgz` file matched, the style
  is skipped with a build-log note; `halcora-lookandfeel-*` then names a
  desktop theme that does not exist and Plasma falls back to Breeze. Check the
  package build log.
- **Kvantum is not in either package list.** The theme installs a Kvantum
  config, but the Kvantum application is an optdepend of the layout packages.
- **Stale release assets.** Five November ISOs still sit on `prealpha` until the
  next ISO build runs.
- **No trademark search** has been done on the name. `docs/LEGAL.md`.

## Failure history (kept short)

1. `./iso/build.sh` exited 126: the executable bit does not survive checkout.
   Fixed by invoking `bash ./iso/build.sh`.
2. The ISO build failed because `syslinux` was missing from the package list.
   Fixed in `33fee82`.
3. The `Check` workflow failed in twelve seconds on `error: target not found:
   archlinux-keyring` — `archlinux:latest` ships no pacman databases. Fixed by
   syncing first.
4. ISO runs 11–15 (2026-12-27) failed in the new "Build Halcora packages" step;
   `e13c4f4` created the Kvantum and desktop-theme parent directories the theme
   package copies into. Run 16 on `e13c4f4` succeeded for both tiers and
   published the release.

## The installer is ours now (ADR-17)

`iso/overlay/usr/local/bin/halcora-install` is a bash script over Arch base
tools (`sfdisk`, `mkfs.*`, `unsquashfs`, `arch-chroot`, `grub-install`,
`genfstab`). It removes the live leftovers itself: `live.conf`, `autologin.conf`,
the polkit rule, the logind drop-in, the installer desktop entry and scripts,
the live SDDM drop-in, `/home/live`, the `live:` account lines and
`/etc/machine-id`. Calamares is gone from `iso/`; the `Check` workflow fails if
it returns there. Its `/etc/calamares` branding files survive only inside
`halcora-branding`, which is not in the image.

**Nothing in the installer has run.** It partitions disks, and its first real
execution is also its first test. `docs/TESTING.md` covers how to report it.
