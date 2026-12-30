# Handoff

For an agent with less context than the one that wrote this. Everything here is
either a procedure you can follow mechanically or a fact you cannot derive from
the code. If something is neither, it is not in here on purpose.

Read `AGENTS.md` first if you have not.

---

## The mental model, in six sentences

Halcora is an Arch Linux distribution built by archiso. We do not write a
desktop: we package KDE Plasma and change its Global Theme, which is a bundle of
panel layout, colours, icons, cursor and window decoration as plain files. We
do not use Calamares any more: Halcora installs itself with a bash script,
`iso/overlay/usr/local/bin/halcora-install`, which unpacks the live system's
squashfs image onto the target disk (ADR-17). So almost all "our" code is
configuration, and the scripts are genuinely small. The design goal is that
someone arriving from Windows finds nothing to relearn, and the visual goal is
HyperOS on top of a Windows-shaped skeleton. On 2026-12-30 the live images
built from `86c91e3` booted in QEMU/KVM with Welcome Center suppressed, the
Halcora wallpaper selected after the Windows layout, and `C.UTF-8` active. The
first install run, on the `86c91e3` full ISO, completed but left a disk that
stopped at `grub>` (empty `/boot`, no Linux entry in `grub.cfg`). Commit
`e4c51f7` fixed the installer; its rebuilt full ISO installed to a blank 20 GiB
QEMU disk and rebooted to the installed Plasma desktop, but left
`systemd-networkd-wait-online.service` failed (removing `/etc/machine-id` made
systemd's first-boot preset re-enable networkd; the VM has no NIC). Commit
`7ee0d10` fixed that with a fresh machine ID and networkd masks in the target;
the first UEFI attempt on `7ee0d10` then hit an `lsblk`/udev partition race at
`mkfs.fat`, which `831c504` fixed with `udevadm settle` and a retry loop. On
`831c504`, the full ISO installed and booted on **BIOS** and **UEFI/OVMF** and
the lite ISO on **UEFI/OVMF**; all three print `systemctl --failed` → `0 loaded
units listed.` Details: `docs/boot-proof/README.md` and
`docs/boot-proof/831c504-install-notes.md`.

## What "verified" means here

Three different claims get confused. Keep them apart in everything you write:

- **"CI is green"** — GitHub built the packages and the ISO. Checkable by you.
  Say only this.
- **"It booted"** — only what a recorded boot, its screenshots and its report
  show. Quote the report and name what was not exercised.
- **"It works"** — never say this. You cannot know.

---

## Procedures

### P1 — Change the package set

1. Read `iso/profile/packages-full.x86_64` and `iso/profile/packages-lite.x86_64`.
2. Edit the right one. One package name per line, `#` comments allowed.
3. Confirm each name exists: https://archlinux.org/packages/?q=NAME
   (a name that does not exist fails the build with `target not found`).
4. Remember the 2 GiB limit in `docs/STATE.md`. The booted and installed
   `831c504` full image is 1,992,196,096 bytes (1.86 GiB), leaving 155,287,552
   bytes (~148.1 MiB) of headroom. Check the full image's size before adding
   packages. Prefer removing
   something to adding something.
5. Commit, push to `main`, read the `Check` and `ISO` workflow results.

### P2 — Add or change a file in the live system

1. Put it under `iso/overlay/`, mirroring the path it should have on the target
   (e.g. a file for `/etc/foo.conf` goes to `iso/overlay/etc/foo.conf`).
2. If it needs an owner or mode other than 644/755 owned by root, add an entry to
   `file_permissions` in `iso/profile/profiledef.sh`. mkarchiso flattens
   airootfs otherwise, and a config that needs 0400 will silently be 0644.
3. Commit, push, read CI.

`iso/overlay/` is copied over the live root **after** packages install, so it
wins over anything a package ships.

### P3 — Change how the image is built

Only `iso/build.sh`. It must stay runnable as `bash iso/build.sh`. If you add a
step, put it before the final `mkarchiso` call, and keep the comments explaining
*why* — they are the only defence the next agent has. The Halcora package names
it appends are checked against `packages/*/PKGBUILD` by `check.yml`; keep one
name per line there.

**Never** vendor archiso's `releng` profile into this repo. `build.sh` copies it
from `/usr/share/archiso/configs/releng` at build time. That is deliberate: it
means we cannot drift out of sync with archiso, and it is why this repo has so
little in it.

### P4 — Read a CI failure

1. Open the `ISO` workflow run on GitHub, or use the checks tool.
2. Read the **last** failing step, not the first line of the log. The package
   build step prints its last lines in an annotation.
3. Match it against the table below.
4. Fix exactly that. Push. Do not bundle a second speculative fix.
5. `iso.yml` only triggers on pushes to `main` that touch `iso/**`,
   `packages/**`, `scripts/**` or `.github/workflows/iso.yml`, on pull requests
   that touch those, and on manual `workflow_dispatch`. `Check` has the same
   path filters (plus `store/**`). A push to a branch or a docs-only push runs
   neither workflow, so an `iso/` change on a branch is **unbuilt** until it lands
   on `main` or someone uses Run workflow on that branch. Say "unbuilt", never
   "unchanged".

### P5 — Update the state

At the end of every session, edit `docs/STATE.md`:

- the `Last verified` date and commit
- anything you learned that a future agent could not derive from the code
- the blocker, if it moved

A stale `STATE.md` is worse than no `STATE.md`, because the next agent will
trust it.

### P6 — Build and index the theme packages

1. `./packages/build.sh` as a normal user, never root. It runs `makepkg` per
   package directory and then `repo-add` into `packages/repo`.
2. All eleven packages are built in CI on every ISO run. The 2026-12-30 fix
   round (build `a44e8ef`) applied both layouts in QEMU live boots: the Windows
   layout on BIOS and UEFI, the macOS layout (top bar, menu bar, bottom dock,
   left-side buttons) with `halcora-layout macos`. The Plasma style recolour
   covers all 120 files of the pinned Fluent-kde tree, and the taskbar clock
   shows at 1280x800. The cursor theme and a pixel-level audit of the skin have
   not been done, and the packages have not been tried on an existing Arch
   Plasma desktop. "CI built it" and "one layout looked right" are not "the
   whole theme is finished".
3. Fix exactly the thing it names, rerun, then commit. Do not add a package, and
   do not relax a check, to make a failure go away.
4. On a Plasma 6 machine, `plasma-apply-lookandfeel --list` should show
   `org.halcora.lookandfeel.win` and `.macos`. That is the check that the rename
   worked, and no CI job can do it.
5. An image that contains the packages is one environment variable away:

       sudo HALCORA_REPO=$PWD/packages/repo bash ./iso/build.sh

   CI always sets `HALCORA_REPO` now; without it the ISO builds with stock Plasma.
   To boot an image headlessly, follow the QEMU/KVM recipe in
   `docs/boot-proof/README.md`. Capture the screen with the QEMU monitor's
   `screendump` command and keep the raw capture as proof.

---

## Failure to action

- **`exit 126` on `./iso/build.sh`** — not executable after checkout. Already
  fixed by invoking `bash ./iso/build.sh`. Do not re-add a bare `./`.
- **`error: target not found: NAME`** — that package name does not exist or is
  misspelled. Check on archlinux.org. Do not guess a near-miss.
- **`error: target not found` for a package that certainly exists, and the job
  dies in about ten seconds** — you are in the `Check` workflow and it ran a
  `pacman -S` before a `pacman -Sy`. `archlinux:latest` ships no package
  databases at all. The first pacman command in that workflow must sync them.
  Do not "fix" this by adding the package to a list.
- **`Build Halcora packages` fails in `ISO`** — read the annotation, which holds
  the last lines of the package build log. Run 15 failed because the theme
  package copied into parent directories that did not exist; `e13c4f4` created
  them. Fix the named package, not the workflow.
- **`HALCORA_REPO has no built packages`** — `packages/build.sh` produced
  nothing. Read its output.
- **`No such file: /…` in `file_permissions`** — you listed a path that is not in
  the profile. Add the file, or drop the entry.
- **`syslinux.cfg`/BIOS boot errors** — `bootmodes` includes `bios.syslinux`, so
  `syslinux` must be in both package lists. It was missing once.
- **Release step 422, or "exceeds the 2 GiB release asset limit"** — the full
  image crossed GitHub's cap. Remove packages; do not weaken the measurement.
- **`mkarchiso` finishes but no ISO in `out/`** — check `iso_name` and
  `install_dir` in `profiledef.sh`; `out/*.iso` is a glob and a naming change can
  put the file elsewhere.
- **`install_dir matches the installer's squashfs path` fails in `Check`** —
  `profiledef.sh`'s `install_dir` and `SQUASHFS_GLOB` in `halcora-install` must
  name the same path. Change both or neither.
- **`Nothing depends on Calamares any more` fails in `Check`** — a lowercase
  `calamares` crept back into `iso/profile`, `iso/overlay` or `iso/build.sh`.
  Remove it; the installer is `halcora-install` (ADR-17).
- **An installed disk stops at `grub>` and `grub.cfg` has no Linux entry** —
  this happened on the first install run (full ISO from `86c91e3`): archiso
  keeps the kernel on the ISO, so the target `/boot` held only `grub/`, and its
  mkinitcpio hook ran instead of the target's. Fixed in `e4c51f7`: copy
  `/usr/lib/modules/*/vmlinuz` to `/boot/vmlinuz-linux`, remove
  `/etc/mkinitcpio.conf.d/archiso.conf`, run `mkinitcpio -P`, then assert
  `/vmlinuz-linux` and `initramfs-linux.img` are in `grub.cfg`. Do not ship an
  image without that.
- **`mkfs.fat: unable to open : No such file or directory` after `sfdisk` on
  UEFI** — this happened on the first UEFI install on `7ee0d10`: sfdisk created
  `/dev/vda1` and `/dev/vda2` but `lsblk` ran before udev exposed them, so the
  ESP path was empty. Fixed in `831c504`: `udevadm settle`, then retry `lsblk
  -lnpo PATH,PARTN` until the partition block device exists (`wait_part`). Keep
  the retry loop for the BIOS partition too.
- **`systemd-networkd-wait-online.service` was `failed` on an installed system
  (fixed in `7ee0d10`)** — removing `/etc/machine-id` made systemd's first boot
  apply the preset policy and re-enable `systemd-networkd` and its wait-online
  unit, which timed out with no NIC. `halcora-install` now removes old target
  `/etc/machine-id` and `/var/lib/dbus/machine-id`, runs `systemd-machine-id-setup`
  in the target, asserts a 32-hex ID, and masks the three networkd units so the
  preset cannot re-enable them. Proved on `831c504` (BIOS full, UEFI full, UEFI
  lite): `0 loaded units listed.` Do not remove these steps.
- **The installed desktop keeps the live layout/wallpaper, or the first-run
  dialog reappears** — `halcora-install` copies the live account's `~/.config`
  (including `halcora/first-run-done`, kdeglobals, plasma-org.kde.plasma-desktop
  and plasmarc) to the new account. Keep that copy when editing the installer.
- **`cd: no such file or directory: $srcdir/Something`** — the `source=` alias
  and the directory the build `cd`s into disagree. For a git source, makepkg
  checks out into a directory named after the alias, so the alias must be spelled
  exactly like the upstream repository. CI checks this one; if it fires, fix the
  alias rather than the `cd`.
- **The build log says "the Plasma style was NOT installed"** — no Fluent
  `.svgz` file contained any mapped colour literal. Nothing is broken: the
  palette, decoration and Kvantum theme still install, and Plasma falls back to
  Breeze for the desktop theme. Re-check the literals in the pinned Fluent-kde
  tree and correct the map in `halcora-theme-hyperos`. Do not remove the check.
- **`ERROR: the Plasma style accent did not match`** — the map matched files but
  none contained the accent literal. The build stops instead of shipping an
  unaccented style. The pinned tree has `#3daee9` in 69 files; if upstream
  changed it, update the map and the accent assertion together.
- **A layout package fails in `rewrite-lookandfeel-defaults`** — upstream renamed
  or duplicated the `name=` key under `[plasmarc][Theme]`. The helper is
  section-scoped on purpose and refuses to guess. Inspect the real
  `contents/defaults`, then update the helper and its fixture test in
  `check.yml`; do not fall back to a global `sed 's/^name=/'`.
- **`halcora-lookandfeel-win` fails in `rewrite-layout-wallpaper`** — upstream
  Fluent renamed or removed the hard-coded `/home/vince/...` wallpaper path in
  its layout JS. Inspect the real `contents/layouts/org.kde.plasma.desktop-layout.js`,
  update `scripts/rewrite-layout-wallpaper` and its fixture test in `check.yml`,
  and keep the target pointed at an installed Halcora wallpaper.
- **`gd-`/Qt apps look unstyled after a rebuild** — Kvantum keys its style on the
  directory name, so `HalcoraHyperOS.kvconfig` and `HalcoraHyperOS.svg` (plus the
  `HalcoraHyperOSDark.*` pair) must match `HalcoraHyperOS/`. Renaming one without
  the other silently disables it. `kvantum` is in both package lists and is a
  hard dependency of `halcora-theme-hyperos`; that package installs
  `/etc/xdg/Kvantum/kvantum.kvconfig` selecting `HalcoraHyperOS`.
- **Discover shows no featured listing** — Discover hard-codes
  `/usr/share/discover/featuredurlrc`, not `/etc/xdg/featuredurlrc`. That is
  where `halcora-branding` installs it. The listing has not yet been loaded in
  Discover.
- **`makepkg` fails inside `build()`, running an upstream `install.sh`** — the
  upstream moved. Re-read its `install.sh` and its tree rather than guessing at
  flags, and bump the commit in `source=` and the version in `pkgver` together.
  `scripts/fetch-themes.sh` prints the new HEAD.
- **`cp: cannot stat …/plasma/look-and-feel/…` in a layout package** — upstream
  renamed its Global Theme directory. `package()` copies named items on purpose:
  a wildcard would also ship the Liquid and HiDPI variants upstream installs
  unconditionally. Update the names.
- **`Running makepkg as root is not allowed`** — correct, and load-bearing. The
  layout packages let upstream's installer choose between `$HOME` and
  `/usr/share` based on `$UID`, so building as root would write to the build
  machine's `/usr/share`. Run `packages/build.sh` as a normal user.
- **A layout id disappears from `plasma-apply-lookandfeel --list`** — the
  `Id`/`X-KDE-PluginInfo-Name` rename in the PKGBUILD stopped matching. The
  check workflow catches the opposite case (an id no package produces), not a
  rename that silently half-worked.
- **Anything about `profiledef.sh` variables** — compare against upstream's
  `configs/releng/profiledef.sh` for the archiso version Arch currently ships.
  Ours is meant to mirror it exactly except for naming and `file_permissions`.

---

## Do not

- Do not add translations, ARM support, or Windows application compatibility.
- Do not add a second package manager, build system, or dependency.
- Do not add Calamares back (ADR-17).
- Do not "clean up" files the task did not ask about. This repo is small and
  deliberately sparse; apparent dead ends are usually documented decisions.
- Do not rewrite `docs/DECISIONS.md` decisions to match what you did. If you
  disagree with one, say so in your reply.
- Do not invent upstream behaviour — Plasma theme ids, archiso variables, package
  names. If you have not read it, say you have not read it.
- Do not create a GitHub release by hand. CI owns the `prealpha` tag.
- Do not promise a fix. Report what you changed and what CI said.

---

## Glossary

- **archiso** — the Arch tool that builds a live ISO from a *profile*.
- **releng** — archiso's own reference profile (`configs/releng`). We overlay it.
- **`mkarchiso`** — the command that does the build. Runs as root, mounts things,
  needs loop devices, hence the privileged container in CI.
- **`airootfs`** — the live system's root filesystem, before it is packed.
- **overlay** — our files copied over `airootfs`. `iso/overlay/` here.
- **squashfs** — the compressed read-only image the live system boots from.
- **`halcora-install`** — our installer (ADR-17), started by `halcora-installer`
  through pkexec in a Konsole window. Erases the disk it is pointed at. It
  partitions, unpacks the squashfs, copies the kernel and the live `~/.config`,
  builds the initramfs, installs GRUB (BIOS; on UEFI first a named `Halcora`
  NVRAM entry and then the `--removable` fallback), removes live leftovers,
  creates the user, generates a fresh machine ID and masks the networkd units.
  Proven on `831c504`: full ISO on BIOS and UEFI/OVMF, lite ISO on UEFI/OVMF;
  on `a44e8ef`: full ISO on UEFI/OVMF with a named `Halcora` entry. Real
  hardware is untested.
- **Calamares** — the installer this project used before ADR-17. Gone from
  `iso/`; only inert branding files remain in the `halcora-branding` package.
- **Global Theme / KFE / Look-and-Feel** — one Plasma package containing panel
  layout, colours, icons, cursor, decoration, splash. Swappable at runtime with
  `plasma-apply-lookandfeel`. This is the whole layout-switcher feature.
- **SDDM** — the login screen. The live image autologins the `live` account on
  Wayland (`Session=plasma`); the installer removes that drop-in, so the
  installed system asks for the new user's password.
- **sysusers.d** — declarative user creation at boot. Our `live` user comes from
  `iso/overlay/etc/sysusers.d/live.conf`, not from a hand-written `/etc/passwd`.
- **nouveau** — the open NVIDIA driver. The live session uses it; the proprietary
  driver is a later task (ADR-16).
- **`prealpha`** — the single moving pre-release tag CI publishes to.

---

## If the repo has changed since this was written

It will have. Check, in this order:

1. `git log --oneline -15` — what happened since the commit in `docs/STATE.md`.
2. `docs/STATE.md` — the previous agent's verified state. Trust its *dates*, not
   its optimism.
3. `docs/TASKS.md` — which checkboxes are ticked. The first unfinished one is
   yours.
4. `git diff <last verified commit>..HEAD --stat` — the shape of the change.

Then re-verify the two facts that matter most, because they expire:

- the ISO's size against the 2 GiB cap (`docs/STATE.md` has the numbers to beat);
- which image has been booted, how far it got, and what is still untested — see
  `docs/STATE.md` and `docs/boot-proof/README.md`.

If this document contradicts the code, **the code wins**, and you should fix this
document in the same commit.
