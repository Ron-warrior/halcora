# Prompts

Copy-paste these to start a session with a smaller model. They assume the model
can read the repository and nothing else.

---

## First prompt, empty session

    You are continuing work on the Halcora repository:
    https://github.com/Ron-warrior/halcora

    Read these files, in this order, before doing anything else:
      1. AGENTS.md
      2. docs/STATE.md
      3. docs/TASKS.md
      4. docs/HANDOFF.md

    Then tell me, in under 150 words: what has been verified, what has never
    been tested, and which task is next. Do not change any files yet.

    Rules you must keep to all session:
    - Do not claim more than was actually run. Say what CI said, what the
      recorded boot in docs/boot-proof showed, and what I told you. A QEMU boot
      proves only what its screenshots and report show.
    - Do the first unfinished task in docs/TASKS.md only.
    - Keep main buildable. Half-finished work goes on a branch.
    - Read any file before editing it.
    - At the end of the session, update docs/STATE.md.

---

## When CI fails

    The ISO workflow failed. Here is the last failing step's log:

    <paste the log>

    Find the cause using the failure-to-action table in docs/HANDOFF.md. Fix
    exactly one thing. Tell me what you changed and why before you push, and do
    not claim it will work — say what the next CI run will tell us.

---

## When I have booted it

    Boot report:

    <paste the filled-in template from docs/TESTING.md>

    Fix only the first problem in the boot sequence. If the report is missing
    something you need to diagnose it, ask me for that specific thing rather than
    guessing.

---

## When I want to stop for the day

    Before you finish: update docs/STATE.md with what CI verified, what I
    reported, what you changed, and what the next task is. Then commit and push
    everything. Confirm the working tree is clean.

---

## When it has drifted

    The repository has changed since docs/STATE.md was written. Follow the
    "If the repo has changed since this was written" section of
    docs/HANDOFF.md, re-verify the state against the code, and update STATE.md
    before starting on any task.

---

## When you have an Arch machine

    I have an Arch machine. Walk me through `packages/build.sh` and tell me what
    each failure means as it happens.

    Then, if the packages build, check that
    `plasma-apply-lookandfeel --list` shows both ids, and tell me what the
    desktop looks like with each layout applied. That report is worth more than
    the packages themselves: the theme packages have not yet been tried on a
    real Plasma desktop (in QEMU live boots of the 2026.12.30 image built from
    a44e8ef both layouts were applied with halcora-layout, and the installed
    systems from 831c504 kept the Windows layout; neither layout has been tried
    on an existing Arch Plasma desktop).

---

## Picking up the packages

    The packages on main are built by CI on every ISO run. On 2026.12.30 the
    2026.12.30 image built from a44e8ef booted live in QEMU on BIOS and
    UEFI/OVMF and the lite image on BIOS: both layouts were applied
    (halcora-layout macos showed the top bar, menu bar, bottom dock and
    left-side buttons), the Plasma style recolour covers all 120 files, and the
    taskbar clock shows at 1280x800. The full ISO installed on UEFI/OVMF and
    left a named Halcora NVRAM entry. The images built from 831c504 were
    installed and rebooted in QEMU: full on BIOS and UEFI/OVMF, lite on
    UEFI/OVMF, all with systemctl --failed printing 0 loaded units listed.
    (Earlier: 86c91e3 live boots; e4c51f7 fixed the grub> install bug but left
    systemd-networkd-wait-online failed; 7ee0d10 added the fresh machine ID and
    networkd masks; 831c504 fixed the first UEFI attempt's partition race.)
    Real hardware, network, sound, Secure Boot, install-alongside, Discover and
    Windows are still open. Read docs/STATE.md first.

    `packages/install-existing-plasma.sh` has never been run on a real Plasma
    desktop. Say which you mean when you say "verified".

    Do not merge or rewrite history without telling me first.

