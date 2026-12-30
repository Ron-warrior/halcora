# Contributing to Halcora

Thanks for looking. This project is an early prealpha and the most useful help
is testing, screenshots and plain bug reports.

## The best first contributions

1. **Boot the ISO in a virtual machine.** Use QEMU, VirtualBox or VMware on any
   machine you can spare. Follow [docs/TESTING.md](docs/TESTING.md) and open an
   issue with the filled-in report. You do not need to know Arch. "It stopped at
   this screen, here is the photo" is exactly what we need. QEMU/KVM boots of
   the full and lite live images and three clean install-and-reboots on
   `831c504` (full on BIOS and UEFI/OVMF, lite on UEFI/OVMF, all with
   `systemctl --failed` printing `0 loaded units listed.`) are recorded in
   [docs/boot-proof/README.md](docs/boot-proof/README.md). Real hardware,
   Secure Boot, network with a real link, sound, the macOS layout, lite on BIOS
   and a named UEFI NVRAM boot entry are still open.
2. **Try the theme on Arch + KDE Plasma 6.** Run
   `bash packages/install-existing-plasma.sh win` (or `macos`) on a Plasma 6
   desktop and post a screenshot or the error text.
3. **Report what breaks.** Open an issue with what you ran, what you expected and
   what happened. Paste the whole error message.
4. **Pick a good first issue.** See the
   [good first issues](https://github.com/Ron-warrior/halcora/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22).

## Ground rules

- **Do not claim something works unless you ran it.** Say what you ran and what
  it printed. This repository's docs are written that way on purpose.
- **Small commits.** One change per commit, with a plain message that says why.
- **Never run the build on someone else's machine.** CI is the build host: push
  to a branch, open a pull request, let GitHub Actions run the checks and the ISO
  build.
- **Do not weaken a check** to make a failure go away. Fix the cause, or say in
  the issue why the check is wrong.
- **Keep the palette in `halcora-theme-hyperos`.** CI fails if a literal colour
  appears elsewhere, apart from the brand assets in `halcora-branding`.
- **No Apple or Microsoft logos or trademarks.** See [docs/LEGAL.md](docs/LEGAL.md).

## How to send a change

1. Fork the repository and create a branch.
2. Make your change. Run the checks locally if you can: `bash -n` on shell files
   is the minimum.
3. Open a pull request. The **Check** workflow runs on every pull request; the
   **ISO** workflow builds both images for pull requests that change `iso/`,
   `packages/`, `scripts/` or its workflow. Neither needs anything on your machine.
4. Say in the pull request what you ran and what the result was.

If you are an AI agent, read `AGENTS.md` first: it describes the working loop and
the rules for this repository.
