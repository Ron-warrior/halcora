# store — the curated storefront

KDE Discover already is the store. What we add is a featured listing: one JSON
document and one configuration file, both shipped by `halcora-branding`, which
is built in CI and installed in the image from this commit. No code, no custom
storefront.

## The mechanism

`halcora-branding` installs:

- `/usr/share/discover/featuredurlrc`:

      [Software]
      FeaturedListingURL=file:///usr/share/halcora/featured.json

  Discover reads this exact path (`FeaturedModel.cpp` hard-codes it); it does
  not read `/etc/xdg/featuredurlrc`.

- `/usr/share/halcora/featured.json` — twelve `appstream://` ids chosen for
  recognisability: Firefox, Thunderbird, VLC, LibreOffice, GIMP, Kdenlive,
  Spotify, Steam, Discord, Signal, Telegram, OBS Studio.

Discover fetches that URL and populates its "Editor's Choice" section. The
schema reference is KDE's own live listing:

    https://autoconfig.kde.org/discover/featured-5.9.json

## Why not write a store

Because a storefront is a *policy* surface, not a program, and Discover's is
already the best-maintained one on Linux. Our job is the curation: a list of
applications that a Windows refugee can recognise or immediately understand,
which is a content problem, not a code problem.

## Open questions

- **How much of the package catalogue to expose.** ADR-9 leans towards showing
  only Flatpak in the UI and keeping pacman for our own packages, because a
  user who has never encountered a Python dependency should not meet one by
  accident.

## Not verified

`featured.json` and `featuredurlrc` exist, and the `Check` workflow verifies
that the JSON parses and that every entry starts with `appstream://`. The files
are installed by `halcora-branding` in the rebuilt image, but nobody has loaded
the listing in Discover yet. The 2026.12.30 image that booted on 2026-12-30
predated `halcora-branding`, so it had no store listing.

The URL is `file:///usr/share/halcora/featured.json`, so no hosting is needed.
That works only because the file ships with `halcora-branding`; if the list ever
needs to change without a package update, it has to move to a URL and be hosted.

Every id assumes a Flatpak remote is enabled, which is Discover's job and not
this file's. The lite image has neither Discover nor Flatpak.
