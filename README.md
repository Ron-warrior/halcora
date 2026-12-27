# Halcora

A Linux desktop distribution that **looks like Xiaomi HyperOS**, ships a
**Windows-style layout by default**, offers a **macOS-style layout as an option**,
and is built to be unthreatening to people arriving from Windows.

Status: **the live ISO builds in CI and is downloadable, and has never been
booted.** The installer has never completed an install. Eleven packages exist on
`main` — the layouts, the HyperOS theme, icons, cursors, branding, a first-run
question and a migration tool — and **none of them has been built**, so the
current image is a boot-and-install test, not a design test.

---

## The one decision everything else follows from

KDE Plasma 6 already contains a layout switcher. It is called a *Global Theme*
(formerly *Look and Feel*), and `plasma-apply-lookandfeel` is its command line.

A Global Theme package bundles a panel layout template, a colour scheme, a Plasma
style, an icon theme, a cursor theme, window decorations, a splash screen and
fonts — each as plain files. Several can be installed side by side and switched
at runtime, non-interactively.

That means `halcora-layout win` and `halcora-layout macos` are two package ids and
one `plasma-apply-lookandfeel` invocation. The flagship feature of distributions
like Zorin OS costs about thirty lines of shell, because Plasma solved it first.

The entire project is an application of that principle: find the thing that is
already done, and package it rather than write it.

## The name

**Halcora.** Coined, not a word in any language we know of, and a GitHub search
for it returns no repositories at all — about as unclaimed as a name gets. It is
also not trademark-adjacent: no Harmony, no Windows, no Apple. See `LEGAL.md`
for why that matters and what still needs checking before anything is public.

## What we author vs. what we borrow

- **Borrowed:** the base system, package manager, desktop shell, live image
  tooling, app store, two of the three visual themes, the GPU detection tool, the
  file manager, the migration logic. Enumerated with licences and pinning
  strategy in `docs/REUSE.md`.
- **Authored:** **the installer**, the HyperOS palette, a recoloured window
  decoration and Kvantum configuration, two wallpapers, one first-run question, a
  read-only Windows import tool, and the thin glue between all of it.

The installer is the first thing this project has taken back from upstream: it
used to be Calamares, configured by us, and is now our own script (ADR-17). The
direction is independence, not glue.

## The three visual identities, stacked rather than mixed

- **Windows** owns the default skeleton: taskbar, launcher, tray, window
  snapping, the habits switchers already have.
- **macOS** owns the optional skeleton: menu bar, dock, traffic lights,
  Mission-Control recents.
- **HyperOS** owns the skin in both cases: geometry, radii, colour, type, blur,
  accents.

Never averaged. One skeleton at a time, one surface language on top.

## Non-goals

- Not a new compositor, kernel, init system or package manager.
- Not a phone OS. Desktop x86_64 only.
- Not a Windows compatibility layer; no `.exe` promises of any kind.
- Not translated. English only for the foreseeable future.
- Not an attempt to out-do Arch, Plasma, Calamares or archiso. They are the
  supply chain.

## Already on KDE Plasma?

You do not need the ISO to try the Halcora look. On Arch Linux running KDE
Plasma 6, with `base-devel` and `git` installed:

    ./packages/install-existing-plasma.sh            # build and install the desktop packages
    ./packages/install-existing-plasma.sh win        # ...and switch to the Windows layout
    ./packages/install-existing-plasma.sh macos      # ...or the macOS layout

It builds and installs seven of the eleven packages: both layouts, both icon
Themes, the cursors, the HyperOS palette and decoration, and the
`halcora-layout` switcher. It skips `halcora-branding` (would overwrite
`/etc/os-release`), `halcora-defaults`, `halcora-first-run` (both only affect
new accounts) and `halcora-migrate`.

Two honest limits. The packages have never been built yet (see
`packages/README.md`), so the first build may fail and say where. And the theme
packages wrap Plasma 6 Global Themes pinned to upstream commits, so Plasma 6.8
is untested rather than known to work. To undo, remove the `halcora-*` packages
with `pacman -Rns` and pick your old Global Theme again.

## Building the ISO

Nothing builds on the user's device, so CI is the build host:

    .github/workflows/iso.yml    # Arch container, mkarchiso, artifact upload

The profile is a delta over archiso's `releng` profile rather than a vendored
copy of it, so it tracks Arch instead of pinning a version. Details and the
current list of known gaps are in `iso/README.md`.

## Where to read next

**If you are an AI agent picking this up:** start at `AGENTS.md`, then
`docs/STATE.md` and `docs/TASKS.md`. Those three exist precisely so you do not
have to reconstruct the situation from the rest of the tree.

- `AGENTS.md` — rules for agents, and the loop you are working in
- `docs/STATE.md` — verified current state, with dates. Update it when you finish
- `docs/BUILDING.md` — the four steps from clone to a desktop, in order
- `docs/TASKS.md` — the ordered queue; do the first unfinished task only
- `docs/HANDOFF.md` — procedures, failure-to-action table, glossary
- `docs/TESTING.md` — the human's boot and install protocol
- `docs/PROMPTS.md` — copy-paste prompts for starting a session
- `docs/VISION.md` — who it is for and what "friendly" concretely means
- `docs/ARCHITECTURE.md` — the layers, and which upstream owns each
- `docs/REUSE.md` — the borrow ledger: every component, its licence, its pin
- `docs/DESIGN.md` — the visual spec and layout component mapping
- `docs/DECISIONS.md` — the settled decisions and why, including what was closed off
- `docs/ROADMAP.md` — phases, ordered ISO-first
- `docs/LEGAL.md` — what we may redistribute, and the three things we may not
- `iso/README.md` — how the image is built and what is still missing from it

## Status

An ISO is published as a moving `prealpha` pre-release, in two tiers:
`halcora-full` for a desktop and `halcora-lite` for a budget laptop. On Windows,
download `Halcora.exe` from that release and double-click it; it works out which
tier this machine should run and downloads that one. See `windows/README.md`.

`index.html` contains two things. A live demo: the v86 emulator boots a 32-bit
Linux in the browser tab, from CDN-hosted assets, and gives you a shell. And a
calculator: the sizing rule and tier choice the Windows app uses, with self-checks.

It is not Halcora in a browser. v86 does not support 64-bit kernels and Halcora is
x86_64 Plasma, so the demo is a 32-bit Linux console. A real Halcora-in-a-tab
needs an i686 port, which is a separate job.
**It has never been booted.** See `docs/STATE.md` for what that does and does not
mean, and `docs/TESTING.md` if you are the person who can change that.

## License

GPL-3.0-or-later. See `LICENSE`.
