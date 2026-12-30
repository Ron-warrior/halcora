# Tasks

**Do the first unfinished task only.** Not two. Not "while I'm here".

Each task states what done looks like, so you can tell whether you finished.
If you cannot tell, you have not finished.

---

## TASK-1 — HUMAN: boot the ISO and report

- [ ] QEMU installs and boots done on BIOS and UEFI (full and lite); real
  hardware, network, sound, Secure Boot and several paths still open.

QEMU/KVM rounds on 2026-12-30 are recorded in `docs/boot-proof/` (boots via
os-kit `bin/qemu-boot.py`). The fix round on **`a44e8ef`**: live full ISO on
BIOS and UEFI/OVMF and lite ISO on BIOS; the Windows taskbar clock shows at
1280x800; `halcora-layout macos` applies the macOS layout (top bar with app
menu, bottom dock, red/yellow/green buttons on the left); the Plasma style
recolour covers all 120 files and was seen at 1280x800 and 1920x1080; the full
ISO installed on UEFI/OVMF, `efibootmgr -v` then shows a named `Boot0008*
Halcora` entry, and the installed disk boots alone through SDDM to the desktop
with **`systemctl --failed` → `0 loaded units listed.`** Earlier: the installed
systems on `831c504` (full on BIOS, full on UEFI/OVMF, lite on UEFI/OVMF) all
rebooted cleanly (`0 loaded units listed.`); earlier live boots on `3657967`,
`f3e282a`, `86c91e3` proved the first-run dialog, wallpaper, Windows layout,
branding, Kvantum and `C.UTF-8`; `e4c51f7` fixed the `grub>` install bug and
`7ee0d10` added the machine ID and networkd masks; `831c504` fixed the UEFI
partition race. Still untested: real hardware, Secure Boot, network with a real
link, sound, install-alongside, `copytoram`, Discover listing, wallpaper
picker, `Halcora.exe` on Windows, `halcora-migrate` from a real NTFS disk,
`install-existing-plasma.sh`, the macOS layout on real hardware, lite install
on BIOS, and booting from the named NVRAM entry itself.

Give the human `docs/TESTING.md` and wait. On Windows, the easiest route is
`Halcora.exe` (or `Halcora-VM.ps1` if it will not start), described in
`windows/README.md`; it runs the ISO in a QEMU window without touching the
Windows disk. Report what was actually seen; do not guess at results.

**Done looks like:** a filled-in report covering real hardware (UEFI and BIOS,
full or lite) and the untested paths above.

**Agent action while waiting:** only TASK-2.

---

## TASK-2 — AGENT: keep the checks green

- [x] `.github/workflows/check.yml` passes on `main`.

Green on the latest code commit, `a44e8ef` (Check run 52801478044, 2026-12-30).
The ISO run on the same commit is 52801478216 (success; release body starts
`Built from a44e8ef73d6cf2eb7f3ec28b4ff906ab48aceb5b.`), the Windows app run
52800863772 (success) and Pages run 52801476793 (success). The proof commit
after `a44e8ef` is docs-only and does not change the checked paths.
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
- [x] Second boot-level problem: the installed system left
  `systemd-networkd-wait-online.service` failed. Fixed in `7ee0d10` (fresh
  machine ID in the target, networkd units masked) and proved clean on
  `831c504` on BIOS, UEFI and lite UEFI (`0 loaded units listed.`).
- [x] Third boot-level problem: the first UEFI install on `7ee0d10` stopped at
  `mkfs.fat: unable to open : No such file or directory` after `sfdisk` because
  `lsblk` ran before udev showed the new partitions. Fixed in `831c504`
  (`udevadm settle` + retry `lsblk -lnpo PATH,PARTN`), proved on UEFI full and
  UEFI lite.
- [x] Fourth round (`a44e8ef`): named UEFI NVRAM entry (`grub-install
  --bootloader-id=Halcora` before the `--removable` fallback), proved with
  `efibootmgr -v` in the live system after install; the taskbar clock at
  1280x800; the macOS layout applied with `halcora-layout macos`; the Plasma
  style recolour covering all 120 files.

Read the latest report. Fix **one** problem: the first one, the earliest in the
boot sequence. Do not fix three at once; if the second fix is wrong you will not
know which change caused what. The next boot-level hardening item is the **live
screen lock** (the live session locks after five minutes idle and has no
password; see `docs/STATE.md`), not another reported dialog bug.

Consult the failure-to-action table in `docs/HANDOFF.md` first.

**Done looks like:** a pushed fix, a green CI run, and a request for the human to
re-test the same thing.

---

## TASK-4 — AGENT: verify the two layout packages

- [x] PKGBUILDs built in CI; Windows layout applied with the Halcora wallpaper
  on live and installed full systems (BIOS and UEFI) and lite UEFI; macOS layout
  applied with `halcora-layout macos` in the `a44e8ef` live boot (top bar, menu
  bar, bottom dock, left-side buttons). Merged to `main` in `8767d41`.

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
in live boots and in the installed full (BIOS/UEFI) and lite (UEFI) systems on
`831c504`, with the Halcora wallpaper. The macOS layout applied in QEMU live
boots on `a44e8ef`; neither layout has been tried on an existing Arch Plasma
desktop.

**Built since:** icon themes, cursors, defaults, first-run, migrate, layout,
branding and the first-run dialog all exist as packages, and the ISO workflow
builds all eleven. `packages/README.md` lists them.

---

## TASK-5 — AGENT: strip live-session leftovers after install

- [x] Verified on three clean installs on `831c504`: full on BIOS, full on UEFI,
  lite on UEFI.

`halcora-install` deletes the live leftovers: the `live` account lines,
`/home/live`, `live.conf`, the live polkit rule, the logind drop-in, the
installer's `.desktop` entry and scripts, the live SDDM autologin drop-in and
the old `/etc/machine-id`. It then generates a fresh machine ID, masks the
networkd units and asserts a 32-hex `/etc/machine-id` in the target. On all
three installed `831c504` systems: `getent passwd live` printed nothing, `/home`
held only `tester`, `/etc/sysusers.d` and `/etc/polkit-1/rules.d` were empty,
there was no `/etc/systemd/system/sddm.service.d`, and
`/etc/sddm.conf.d/10-halcora.conf` held only `[General] NumLock=on` and
`[Theme] Current=breeze`. `systemctl --failed` printed `0 loaded units listed.`
Screenshots: `docs/boot-proof/halcora-2026.12.30-proof-bios-19-leftovers.png`,
`-proof-uefi-22-leftovers.png`, `-proof-lite-12-config-leftovers.png`.

**Done looks like:** two installs on a fixed image, the second with no `live`
user and a clean `systemctl --failed`. Done on BIOS and UEFI/OVMF.

---

## TASK-6 — the HyperOS theme

- [x] Palette, decoration, Kvantum theme and Plasma style recolour written and
  verified against the pinned tree; visual confirmation on live and installed
  `831c504` Windows layouts and on the `a44e8ef` live Windows (1280x800,
  1920x1080) and macOS layouts. The shapes are still Fluent's.

The only authored design work. Fork Fluent-kde's geometry, recolour to the
HyperOS palette, Inter as the UI face. `docs/DESIGN.md` has the rules and
`docs/DECISIONS.md` ADR-4 has the reasoning.

**Done so far:** the palette, the window decoration, recoloured light and dark
Kvantum configs/SVGs, a global `/etc/xdg/Kvantum/kvantum.kvconfig` selecting
`HalcoraHyperOS`, `kvantum` added to both package lists and as a dependency,
and the Plasma style recolour. Running the exact `package()` logic against
pinned Fluent-kde (`44794f2`) changes all 120 `.svgz` files, leaves no mapped
Breeze literal and puts the accent blue in 85 files; the package build fails if
the file count, the changed count, a leftover mapped literal or the accent does
not match. The `831c504` full (BIOS and UEFI) and lite (UEFI) installed systems
show the HyperOS-light Windows shell and Halcora wallpaper; the config
screenshots show `widgetStyle=kvantum`, `ColorScheme=HalcoraHyperOSLight` and
plasmarc `HalcoraHyperOS`, and Dolphin opens as a styled Qt window. The
`a44e8ef` live boot shows the recoloured Windows layout at 1280x800 and
1920x1080 and the macOS layout.

**Still open:** the shapes. Kvantum's and the Plasma style's SVG shapes are
still Fluent's; a pixel-level audit has not been done. The store listing has
not been opened in Discover.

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
  `86c91e3`; installed `831c504`; both layouts applied in `a44e8ef` live
  boots); `chwd` not started.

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
first-run dialog appeared directly on first live login in the `831c504` full
(BIOS/UEFI) and lite (UEFI) runs and in the `a44e8ef` full (BIOS, UEFI/OVMF)
and lite (BIOS) runs, with KDE's Welcome Center no longer covering it; Windows
was chosen there and the macOS layout was applied afterwards with
`halcora-layout macos`. The macOS button in the first-run dialog itself has not
been clicked.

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
