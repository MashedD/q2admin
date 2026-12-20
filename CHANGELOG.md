# Changelog

Changes in this fork of [packetflinger/q2admin](https://github.com/packetflinger/q2admin).
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and
versions follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- The mod gets Q2PRO's extended game API (`GetGameAPIEx`), which OpenTDM's lag
  compensation needs.

## [1.0.0] - 2026-12-20

First release of this fork.

### Added

- 64-bit Windows builds, with `make CONFIG_WIN64=1`.
- GitHub Actions builds every change for Linux (x86_64, ARM64) and Windows
  (32-bit, 64-bit), runs the tests on Linux, and publishes a release for every
  `v*` tag.

### Changed

- Merged `upstream/main` up to 2026-12-14. Sources moved to `src/` and the
  example configs to `config/`. The default vote command is `qvote` instead of
  `vote`. Compare your `q2admin.cfg` with the new example before updating.

### Fixed

- MVD recordings no longer stop after a few seconds: q2admin kicked the dummy
  client that Q2PRO records through.
- A server without a `q2admin.cfg` no longer crashes on the first map:
  `spawnentities_internal_enable` is off by default in the code again.
