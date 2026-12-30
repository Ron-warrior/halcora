# Tasks

**Do the first unfinished task only.** Not two. Not "while I'm here".

Each task states what done looks like, so you can tell whether you finished.
If you cannot tell, you have not finished.

---

## TASK-1 — HUMAN: boot the ISO and report

- [ ] QEMU live boots and one full install-and-reboot done; hardware, UEFI and
  several paths still open.

Four QEMU/KVM rounds were done on 2026-12-30 and recorded in
`docs/boot-proof/`: the first (`3657967`) reached the live Plasma 6 Wayland
desktop and showed the first-run dialog and Windows layout before branding and
Kvantum existed; the second (`f3e282a`) found branding and Kvantum active but
Welcome Center still covering the dialog, the stock KDE flower wallpaper and a
locale warning; the third (`86c91e3`) booted **both full and lite** images and
proved the Halcora first-run dialog directly (no Welcome Center), the Halcora
wallpaper after choosing Windows, Halcora branding, `widgetStyle=kvantum`,
`ColorScheme=HalcoraHyperOSLight`, plasmarc `HalcoraHyperOS`, the desktop
`Image=` path without `/home/vince`, and `C.UTF-8` with no Qt locale warnings.
The fourth used the full `e4c51f7` image, the **fixed installer**: a blank 20 GiB
disk was installed from the live desktop (`vda` twice, `Halcora Tester`,
`tester`, `halcora2026` twice) and rebooted alone through GRUB and SDDM to the
installed Plasma desktop, keeping the Windows layout, wallpaper, Kvantum and
HyperOS-light colours. The first install run, on the `86c91e3` full ISO,
completed but its disk stopped at `grub>` (no kernel or initramfs in `/boot`).
Still broken: `systemd-networkd-wait-online.service` is failed on the installed
system. Still untested: UEFI/OVMF, the macOS layout, network, sound, real
hardware, real Windows machines, the lite image from `e4c51f7` and Discover.

Give the human `docs/TESTING.md` and wait. On Windows, the easiest route is
`Halcora.exe` (or `Halcora-VM.ps1` if it will not start), described in
`windows/README.md`; it runs the ISO in a QEMU window without touching the
Windows disk. Report what was actually seen; do not guess at results.

**Done looks like:** a filled-in report covering real hardware, the installer
and the untested paths above.

**Agent action while waiting:** only TASK-2.

---

## TASK-2 — AGENT: keep the checks green

- [x] `.github/workflows/check.yml` passes on `main`.

Green on the latest code commit, `e4c51f7` (run 52698487987, 2026-12-30). The
install-proof documentation commit is docs-only and does not change the checked
paths.
Run it, read it, fix what it names. It checks what this project's CI has actually
broken before: package names that do not exist, shell scripts that do not parse,
JSON or SVG that does not load, a package the image names that does not exist,
and now the Welcome Center pre-seed and layout wallpaper rewrites.

**Done looks like:** the `Check` workflow green on the latest `main` code
commit.

**Do not** use this task as an excuse to refactor. It is a janitor's job.

---

## TASK-3 — AGENT: fix the first thing the boot report says is broken

- [x] First known boot problem: KDE's Welcome Center covered Halcora's dialog.
  Fixed in `86c91e3` and verified on the full and lite `86c91e3` boots.

The fix pre-seeds `~/.config/plasma-welcomerc` for the live account and
`/etc/skel` (`LastSeenVersion=6.8.4`, `ShowUpdatePage=false`,
`LiveEnvironment=false`) so KDE's kded daemon does not auto-launch Welcome
Center over Halcora's question; `Check` guards those values. The final boot's
first-desktop screenshots show Halcora's dialog directly with no Welcome Center.

Read the latest report. Fix **one** problem: the first one, the earliest in the
boot sequence. Do not fix three at once; if the second fix is wrong you will not
know which change caused what. The next boot-level problem is the first-boot
`systemd-networkd-wait-online.service` failure on the installed system (see
`docs/STATE.md` and the failure-to-action table in `docs/HANDOFF.md`), not
another reported dialog bug.

Consult the failure-to-action table in `docs/HANDOFF.md` first.

**Done looks like:** a pushed fix, a green CI run, and a request for the human to
re-test the same thing.

---

## TASK-4 — AGENT: verify the two layout packages

- [ ] PKGBUILDs built in CI; Windows layout applied with the Halcora wallpaper
  on the `86c91e3` full and lite live boots and the installed `e4c51f7` full
  system; macOS layout untested. Merged to `main` in `8767d41`.

Write the PKGBUILDs that `packages/README.md` describes:

- `halcora-lookandfeel-win` — wraps `vinceliuice/Fluent-kde` (GPL-3.0)
- `halcora-lookandfeel-macos` — wraps `vinceliuice/WhiteSur-kde` (GPL-3.0)

Both install a Plasma Global Theme under the id `org.halcora.lookandfeel.*`.
Pin upstream by commit, never by branch: `scripts/fetch-themes.sh` prints the
current HEADs. Read each upstream's `install.sh` before using it; do not assume
its flags.

**Done looks like:** `makepkg` builds both packages, and
`plasma-apply-lookandfeel --list` on a Plasma 6 desktop shows
`org.halcora.lookandfeel.win` and `.macos`, and each layout looks right when
applied. The build happens in CI on every ISO run. The Windows layout applied
in the `3657967`, `f3e282a` and `86c91e3` QEMU boots; `86c91e3` also proved the
Fluent layout selects the Halcora wallpaper after
`scripts/rewrite-layout-wallpaper` rewrote upstream's invalid `/home/vince`
path. Both now use the section-scoped `scripts/rewrite-lookandfeel-defaults`
helper and select `widgetStyle=kvantum`. The macOS layout and post-fix macOS
package have not been tried on a desktop.

**Built since:** icon themes, cursors, defaults, first-run, migrate, layout,
branding and the first-run dialog all exist as packages, and the ISO workflow
builds all eleven. `packages/README.md` lists them.

---

## TASK-5 — AGENT: strip live-session leftovers after install

- [ ] Verified once on the installed `e4c51f7` system; a second install on a
  fixed image was not repeated.

`halcora-install` deletes the live leftovers: the `live` account lines,
`/home/live`, `live.conf`, the live polkit rule, the logind drop-in, the
installer's `.desktop` entry and scripts, the live SDDM autologin drop-in and
the old `/etc/machine-id`. On the installed system from the `e4c51f7` full ISO
(2026-12-30, QEMU/BIOS): `getent passwd live` printed nothing, `/home` held only
`tester`, `/etc/sysusers.d` and `/etc/polkit-1/rules.d` were empty, there was no
`/etc/systemd/system/sddm.service.d`, and `/etc/sddm.conf.d/10-halcora.conf`
held only `[General] NumLock=on` and `[Theme] Current=breeze`. Screenshots:
`docs/boot-proof/halcora-2026.12.30-install-21-live-leftovers.png` and
`-22-sddm-dropin.png`. **Caveat:** removing `/etc/machine-id` makes systemd's
first boot re-apply the preset policy, which re-enables `systemd-networkd` and
leaves `systemd-networkd-wait-online.service` failed; that is the next installer
fix. The first install run on `86c91e3` was unbootable and fixed in `e4c51f7`.

**Done looks like:** two installs on a fixed image, the second with no `live`
user and a clean `systemctl --failed`.

---

## TASK-6 — the HyperOS theme

- [ ] Palette, decoration, Kvantum theme and partial Plasma style recolour
  written and verified against the pinned tree; visual confirmation on the
  `86c91e3` live Windows layout and the installed `e4c51f7` system, but the
  recolour is still partial and the macOS layout is untested.

The only authored design work. Fork Fluent-kde's geometry, recolour to the
HyperOS palette, Inter as the UI face. `docs/DESIGN.md` has the rules and
`docs/DECISIONS.md` ADR-4 has the reasoning.

**Done so far:** the palette, the window decoration, recoloured light and dark
Kvantum configs/SVGs, a global `/etc/xdg/Kvantum/kvantum.kvconfig` selecting
`HalcoraHyperOS`, `kvantum` added to both package lists and as a dependency,
and a Plasma style recolour. Running the exact `package()` logic against pinned
Fluent-kde (`44794f2`) matched 79 of 120 `.svgz` files and changed the accent in
69 (`#3daee9 -> #3482FF`); the old map touched only 14 files and left Breeze's
accent in 69. The build fails if the accent matches zero files; it skips the
style with a note only if no mapped literal matches at all. The real CI job log
was not downloadable without auth, so that evidence comes from the pinned tree,
not a build log. The `86c91e3` full and lite boots showed the HyperOS-light
Windows shell and Halcora wallpaper; the config screenshot shows
`widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight` and plasmarc
`HalcoraHyperOS`, and Dolphin opens as a styled Qt window. This is visual
confirmation of the Windows layout, not a pixel-level audit. The installed `e4c51f7` full system showed the same
Windows layout, wallpaper, `widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight`
and Plasma theme `HalcoraHyperOS`.

**Still open:** the macOS layout, and the Breeze base colours (`#ffffff`,
`#31363b`, `#666666`, `#eff0f1`, `#fcfcfc`) and 41 untouched `.svgz` files that
make this a partial recolour. Kvantum's SVG shapes are still Fluent's. The
store listing has not been opened in Discover.

**Read this before touching the recolour.** Fluent-kde's Plasma style is not
plain SVG: the files under `plasma/desktoptheme/Fluent/` (note: `Fluent`, not
`Fluent-dark` — that name is created by the installer) are `.svgz`, i.e. gzipped.
A `sed` over them matches nothing. The current map was checked against the
pinned tree; re-check it when bumping Fluent-kde rather than guessing.

**Honest expectation:** it will look like recoloured Fluent long before it looks
like HyperOS. That is expected. Do not stall the queue waiting for beauty.

---

## TASK-7 — NVIDIA, and the parts of first run that remain

- [ ] Boot entry and first-run question done and verified (full and lite
  `86c91e3`); `chwd` not started.

`chwd` at install time, and the proprietary driver itself. The other two pieces
exist:

- `iso/build.sh` generates a second UEFI boot entry from archiso's own, with
  `module_blacklist=nouveau`. It boots the same kernel with the same absent
  driver, so it changes nothing until `chwd` runs at install time: it is the
  entry point for the work, not the work.
- `halcora-first-run` asks one question at login — Windows or macOS layout — and
  offers Xiaomi's MiSans page. It writes its marker before asking.

**Still missing:** `chwd` in the installer, and any evidence that the proprietary
driver loads on the RTX 2060. `docs/DECISIONS.md` ADR-8 and ADR-16. The
first-run dialog appeared directly on first live login in the `86c91e3` full and
lite boots, with KDE's Welcome Center no longer covering it; the macOS choice
itself remains untested.

---

## Explicitly not queued

Do not start these, and do not ask whether you should:

- Translations, i18n, RTL.
- ARM, RISC-V, non-x86_64.
- Any Windows application compatibility, or mentioning `.exe` anywhere.
- A custom compositor, shell or store (the installer is already ours, ADR-17),
  or a second package manager.
- Reproducible builds, a signed repository, update infrastructure.
- Renaming anything.

The reasons are in `docs/DECISIONS.md` and `docs/VISION.md`. If you think one of
them is wrong, write down the argument in your reply and let the human decide.
