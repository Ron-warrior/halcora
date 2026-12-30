# Tasks

**Do the first unfinished task only.** Not two. Not "while I'm here".

Each task states what done looks like, so you can tell whether you finished.
If you cannot tell, you have not finished.

---

## TASK-1 — HUMAN: boot the ISO and report

- [ ] First QEMU boot done; hardware, installer and several paths still open.

A first boot was done on 2026-12-30 in QEMU/KVM and recorded in
`docs/boot-proof/README.md`: the full 2026.12.30 image reached the live Plasma 6
Wayland desktop, showed Halcora's first-run dialog and applied the Windows
layout. It did not test the installer, installed-system reboot, UEFI, the lite
image, the macOS layout, network, sound or real hardware. The booted image also
predated the branding, Kvantum and theme-rewrite fixes now in the tree, so the
rebuilt image needs a fresh boot.

Give the human `docs/TESTING.md` and wait. On Windows, the easiest route is
`Halcora.exe` (or `Halcora-VM.ps1` if it will not start), described in
`windows/README.md`; it runs the ISO in a QEMU window without touching the
Windows disk. Report what was actually seen; do not guess at results.

**Done looks like:** a filled-in report covering real hardware, the installer
and the untested paths above, plus a re-boot of the rebuilt image.

**Agent action while waiting:** only TASK-2.

---

## TASK-2 — AGENT: keep the checks green

- [ ] `.github/workflows/check.yml` passes on `main`.

Run it, read it, fix what it names. It checks what this project's CI has actually
broken before: package names that do not exist, shell scripts that do not parse,
JSON or SVG that does not load, a package the image names that does not exist.

**Done looks like:** the `Check` workflow green on the latest `main`.

**Do not** use this task as an excuse to refactor. It is a janitor's job.

---

## TASK-3 — AGENT: fix the first thing the boot report says is broken

- [ ] First known boot problem: KDE's Welcome Center covered Halcora's dialog.
  Open, not fixed.

Read the latest report. Fix **one** problem: the first one, the earliest in the
boot sequence. Do not fix three at once; if the second fix is wrong you will not
know which change caused what.

Consult the failure-to-action table in `docs/HANDOFF.md` first.

**Done looks like:** a pushed fix, a green CI run, and a request for the human to
re-test the same thing.

---

## TASK-4 — AGENT: verify the two layout packages

- [ ] PKGBUILDs built in CI; Windows layout applied in the 2026-12-30 QEMU
  boot, macOS layout untested. Merged to `main` in `8767d41`.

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
in the first QEMU boot; the macOS layout and post-fix layout packages have not
been tried on a desktop. Both now use the section-scoped
`scripts/rewrite-lookandfeel-defaults` helper and select `widgetStyle=kvantum`.

**Built since:** icon themes, cursors, defaults, first-run, migrate, layout,
branding and the first-run dialog all exist as packages, and the ISO workflow
builds all eleven. `packages/README.md` lists them.

---

## TASK-5 — AGENT: strip live-session leftovers after install

- [ ] Written in `halcora-install`; unverified until an install succeeds.

The installed system used to inherit the `live` account, the SDDM autologin and
the installer's `.desktop` entry. `halcora-install` now deletes them, the live
polkit rule, the logind drop-in, `/home/live` and the `live:` account lines, and
regenerates `/etc/machine-id`. None of that has run on hardware.

**Do not start this before TASK-1 and TASK-3.** Changing an installer that has
never run makes the next failure harder to attribute, not easier.

**Done looks like:** installs twice, and the second install has no `live` user.

---

## TASK-6 — the HyperOS theme

- [ ] Palette, decoration, Kvantum theme and partial Plasma style recolour
  written and verified against the pinned tree; not confirmed visually on a
  desktop.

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
was not downloadable without auth, so this evidence comes from the pinned tree,
not a build log.

**Still open:** visual confirmation on a booted image (the booted 2026.12.30
image had the old map and no Kvantum package), the macOS layout, and the Breeze
base colours (`#ffffff`, `#31363b`, `#666666`, `#eff0f1`, `#fcfcfc`) and 41
untouched `.svgz` files that make this a partial recolour. Kvantum's SVG shapes
are still Fluent's. The Welcome Center covering the first-run dialog is a
separate open boot bug.

**Read this before touching the recolour.** Fluent-kde's Plasma style is not
plain SVG: the files under `plasma/desktoptheme/Fluent/` (note: `Fluent`, not
`Fluent-dark` — that name is created by the installer) are `.svgz`, i.e. gzipped.
A `sed` over them matches nothing. The current map was checked against the
pinned tree; re-check it when bumping Fluent-kde rather than guessing.

**Honest expectation:** it will look like recoloured Fluent long before it looks
like HyperOS. That is expected. Do not stall the queue waiting for beauty.

---

## TASK-7 — NVIDIA, and the parts of first run that remain

- [ ] Boot entry and first-run question done; `chwd` not started.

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
first-run dialog did appear and run in the 2026-12-30 QEMU boot; KDE's Welcome
Center covered it until closed.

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
