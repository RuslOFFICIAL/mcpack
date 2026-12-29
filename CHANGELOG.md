# Changelog

All notable changes to **mcpack** are listed here, newest first.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and this project follows [Semantic Versioning](https://semver.org/).

Each version's date is the date of its last commit.

## [Unreleased]

## [3.1.4] - 2026-12-29

### Security
- Restricted reading configuration files to only needed variables.

## [3.1.3] - 2026-12-29

### Security
- Scripts load only known version keys from `configs/Variables.conf`, blocking environment variable injection.
- `Make-MCPACK.sh` no longer packs symlinked or hidden files.
- `Make-MCPACK.sh` sanitizes pack name and validates version from `manifest.json`, blocking path traversal.

## [3.1.2] - 2026-12-28

### Changed
- `Sync-Fork.sh` now updates `main` only by fast-forward, instead of merging `upstream/main`.

### Fixed
- `Sync-Fork.sh` no longer duplicates commits in forks after upstream history is rewritten. It stops with an error instead.

## [3.1.1] - 2026-12-26

### Added
- `v` before version.

### Changed
- Rewrote `README.md`.
- `[]` names in `.md` files.

## [3.1.0] - 2026-12-21

### Added
- `CHANGELOG.md`, `CONTRIBUTORS.md`.
- `{}` to `$` variables in `scripts/Make-MCPACK.sh`, `scripts/Sync-Fork.sh`, and `scripts/UUIDs-Generator.sh` to prevent possible bugs.

### Changed
- `#!/bin/bash` to `#!/usr/bin/env bash` in `.sh` scripts.

### Removed
- `set -e` in Bash scripts.

### Fixed
- JSON syntax in `README.md`.
- Bugs.

## [3.0.0] - 2026-12-07

### Added
- `SECURITY.md` and `.gitattributes`.
- Bash scripts (`Make-MCPACK.sh`, `UUIDs-Generator.sh`, `Sync-Fork.sh`) replacing legacy Windows Batch scripts.
- `example/texts/languages.json`.

### Changed
- Updated `configs/Variables.conf`, `README.md`, `.gitignore`, and `example/`.

### Fixed
- Bugs across packaging and UUID generation scripts.

## [2.0.0] - 2026-11-14

### Added
- `Sync-Fork` script to synchronize fork branches with upstream `main`.
- `configs/Variables.conf` and reorganized scripts into `scripts/`.

### Changed
- Updated `LICENSE.md` from MIT to GPL and updated `CONTRIBUTING.md`.
- Removed `you` phrasing in `Make-MCPACK.bat` and `README.md`.

### Fixed
- Encoding bug with `UUIDs-Generated.md` (switched from UTF-8 BOM to UTF-8).

## [1.0.2] - 2026-10-23

### Changed
- Converted line endings from CRLF to LF and updated `example/` skinpack files and `CONTRIBUTING.md`.

## [1.0.1] - 2026-10-20

### Added
- `LICENSE.md` (MIT), `CONTRIBUTING.md`, and `CODE_OF_CONDUCT.md`.

## [1.0.0] - 2026-10-17

### Added
- Initial release of the Bedrock skinpack creation toolkit (`Make-MCPACK.bat`, `UUIDs-Generator.bat`, `example/` skinpack template, `README.md`, and `.gitignore`).
