# Changelog

All notable changes to this project are documented here.

## v1.0.7 - 2026-12-26

- Fix startup, help and unattended language selection. Validate the installed Debian release and the next major version before package changes.
- Back up `/etc` before editing sources. Update both legacy and Deb822 files, including security and update suites. Handle external entries individually.
- Stop for manual review of pending configuration files. Use `--xrdp-fix` to opt in to remote desktop setup.
- Require `--auto-reboot` for unattended reboots. `--assume-yes` can still approve package removal and repository changes.
- The preflight requires Python 3 and curl. Run `bash tests/upgrade-safety.sh` to check the source editor and reboot logic without upgrading a system.

## v1.0.6 - 2026-05-24

- Added an explicit script version constant.
- Added a dedicated changelog for release tracking.
- Documented the current version in the README.

## v1.0.5

- Supports automatic and manual Debian target release selection.
- Preserves network configuration during upgrades by default.
- Adds dry-run, xrdp/KDE repair, SSH availability checks, and repository/package safety options.
