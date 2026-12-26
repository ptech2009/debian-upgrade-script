# Debian Upgrade Script

[![Version](https://img.shields.io/badge/version-1.0.7-blue.svg)](CHANGELOG.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Upgrade Debian one major release at a time. Review the dry run and keep a full system backup and console access available. With `--assume-yes`, the script can remove foreign packages and disable third-party repositories. Use the two `--keep-…` options to preserve them.

---

## How the upgrade works

- The script checks the installed Debian release, the requested target and free space. A real upgrade needs at least 5 GiB free on the root filesystem.
- Review `.dpkg-new` and `.ucf-dist` files manually before continuing. A real run stops if these are present.
- The script backs up `/etc` under `/root/upgrade-backup-*` before editing package sources. It handles `.list` and Deb822 `.sources` files, including security and update suites. Review custom mirrors and symlinks before running it. Only Debian domains are classified as official.
- It updates the current release, installs and enables OpenSSH, switches Debian suites and performs the upgrade. It attempts to restore network connectivity by default. See `/var/log/debian-upgrade.log` for the action log.
- Automatic reboots require `--auto-reboot`. The optional xrdp setup requires `--xrdp-fix`.

## Requirements

- Debian, root privileges, network access, Bash, curl, Python 3 and flock
- The script installs aptitude during a real run. A dry run can only list foreign packages if aptitude is already installed.

## 🔧 Command-Line Options

```
--auto-reboot            Automatically reboots after the upgrade is complete.
--assume-yes, --non-interactive   Confirm source and package changes.
--keep-foreign-packages  Keep foreign (non-official Debian) packages.
--keep-external-repos    Keep external repositories.
--no-preserve-network    Do not snapshot/restore network configuration.
--xrdp-fix               Install and enable xrdp with optional KDE session setup.
--dry-run                Simulate steps without making changes.
-h, --help               Show usage.
```

---

## 💡 Examples

Upgrade with automatic reboot:
```bash
sudo ./debian-upgrade.sh --assume-yes --auto-reboot
```

Upgrade with manual control:
```bash
sudo ./debian-upgrade.sh
```

Keep external repositories and foreign packages:
```bash
sudo ./debian-upgrade.sh --assume-yes --keep-foreign-packages --keep-external-repos
```

Dry-run only (no changes):
```bash
sudo ./debian-upgrade.sh --dry-run
```

---

## 📝 Manual Target Version

The default `TARGET_VERSION=auto` resolves Debian stable. If your system is more than one release behind, select the next release by codename first. For example, on Bookworm run

```bash
sudo TARGET_VERSION=trixie ./debian-upgrade.sh --dry-run
```

To test the source editor and reboot logic without root, run `bash tests/upgrade-safety.sh`.

---

## 🖥 Installation

Clone the repository:
```bash
git clone https://github.com/ptech2009/debian-upgrade-script.git
```

Enter the script directory:
```bash
cd debian-upgrade-script
```

Make the script executable:
```bash
chmod +x debian-upgrade.sh
```

Run the script:
```bash
sudo ./debian-upgrade.sh [options]
```

---

## 🔖 Versioning

This project follows **Semantic Versioning**.
The current script version is **1.0.7**.
See [CHANGELOG.md](CHANGELOG.md) and [Releases](../../releases) for available versions.

---

## 📄 License

This project is licensed under the MIT License.  
See the LICENSE file for details.  

---

## ✉️ Contact

For questions or suggestions, please open a GitHub Issue or email: **ptech09@schumacher.or.at**  

---

## ⚠️ Important

Always perform a **full system backup** before upgrading.  
Despite the script’s safety checks, unexpected issues can still occur in rare cases.
