# Important Disclaimer
All content within this repository, with the exception of this section of the README.md, is AI generated and mostly unreviewed. For now, this is simply a personal project. Future updates with more manual review may or may not come, but I'll try to keep an eye on this repository in case there are any issues or PR's.

# trek-haos

Personal Home Assistant add-on packaging the official
[TREK](https://github.com/liketrek/TREK) travel-planner image
(`mauriceboe/trek`), with automatic version tracking via Renovate.

Licensed AGPL-3.0-only, consistent with upstream TREK. Use of the upstream
image and software remains subject to upstream license terms.

## How updates work

1. A new `mauriceboe/trek` tag is published on Docker Hub.
2. Renovate (GitHub App) opens a PR bumping `trek/config.yaml` and
   `trek/build.yaml` together. Releases younger than 3 days are skipped.
3. CI validates metadata consistency and verifies the tag is published for
   both amd64 and arm64 before the PR can merge.
4. GitHub native auto-merge completes the merge.
5. A `vX.Y.Z` tag is stamped on main.
6. Home Assistant Supervisor refreshes this repo on its own cycle, sees the
   new `version:` in `trek/config.yaml`, and — with the add-on's "Auto update"
   toggle enabled (or an `update.install` automation) — installs it.
   Git tags are not involved in update detection at all.

## Installation

Add `https://github.com/ageekdude/trek-hass-app` as an add-on repository,
then install **TREK**. The image is built on-device at install time (a few
minutes; it is the upstream image plus `jq`).

## First boot

- If you set an `encryption_key` option it is used; otherwise TREK auto-generates
  one. Generate one with `openssl rand -hex 32` for the strongest setup.
- If you set admin email/password they are used on first boot; otherwise TREK
  prints the seeded admin credentials to the add-on log.

## Data

All TREK data lives in the add-on share (`/data/trek-data`, `/data/trek-uploads`
inside the container), which is included in HA backups and survives updates.
