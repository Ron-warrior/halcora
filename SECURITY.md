# Security policy

## Reporting a vulnerability

Please report security issues privately through GitHub's
[private vulnerability reporting](https://github.com/Ron-warrior/halcora/security/advisories/new)
rather than in a public issue. Include the affected file (`iso/`, `packages/`,
`windows/`), what an attacker gains, and a description of the environment.

## Supported versions

Halcora is prealpha. Only the latest `main` and the latest `prealpha` release
receive fixes; older images are not patched.

## Scope

- **In scope:** the installer (`iso/overlay/usr/local/bin/halcora-install` and
  `halcora-installer`), first-run and migration scripts, the Windows VM launcher
  `Halcora.exe`/`Halcora.Launcher`, the layout switcher and the PKGBUILDs in
  `packages/`.
- **Out of scope:** vulnerabilities in upstream Arch packages, KDE Plasma,
  Fluent-kde or WhiteSur-kde, which should go to their maintainers; and the fact
  that the project is unreviewed prealpha software, which is stated on the
  README.

## Notes on the design

- The installer runs as root and erases a whole disk by design. Reports about it
  touching a disk it was not pointed at, or writing to the Windows partition,
  are in scope and important.
- The Windows launcher runs the ISO inside QEMU; reports about it escaping the
  guest or modifying the host disk are in scope.
