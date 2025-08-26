# GrapheneOS Installer & Configurator (TUI/CLI)

A Python CLI/TUI to assist with installing GrapheneOS on supported Pixel devices, configuring VPN (OpenVPN), and guiding APN setup.

Quick start:

- Ensure Python 3.9+
- Install dependencies: `pip install -e .`
- Check environment: `graphene-installer doctor`
- Install GrapheneOS (guided): `graphene-installer install`
- Install GrapheneOS (auto CLI): `graphene-installer install --auto`
- Pre-install wizard (bootloader unlock): `graphene-installer prep --model pixel-8`
- Check device status: `graphene-installer status`
- End-to-end provisioning: `graphene-installer provision --apk /path/OpenVPN.apk --ovpn /path/profile.ovpn --username <user>`
- Configure OpenVPN: `graphene-installer vpn --apk path/to/openvpn.apk --ovpn path/to/profile.ovpn --username youruser`
- APN helper: `graphene-installer apn`

Notes:
- Auto flashing currently supports macOS/Linux and will download the official factory image, verify SHA256, extract, and run the included `flash-all.sh`.
- You must enable OEM unlocking, connect the device in bootloader (fastboot) mode, and confirm unlock/relock prompts on-device.
- Windows users should use the guided Web Installer: https://grapheneos.org/install/web
- The pre-install wizard provides detailed OEM unlock guidance with links and ANSI-styled steps using Rich.
 - `provision` runs: unlock (if needed) → auto flash → you complete initial setup + enable USB debugging → VPN push → optional relock.

## Install the CLI (global user install)

This repo ships an installer script that checks prerequisites and installs the CLI via `pipx` so `graphene-installer` is on your PATH.

- Run installer:
  - `chmod +x scripts/install.sh && ./scripts/install.sh`
  - Dry run only: `./scripts/install.sh --dry-run`

What it does:
- Detects OS/package manager and installs, if missing:
  - `python3` (+ `pip`/`venv`), `pipx`
  - `adb`/`fastboot` (Android platform-tools)
  - `ssh-keygen` (OpenSSH) for factory image signature verification
- Supports: Homebrew (macOS), apt (Ubuntu/Debian), dnf (Fedora), pacman (Arch), zypper (openSUSE)
- Installs this project via `pipx install`, enabling `graphene-installer` as a global user command

Uninstall:
- `pipx uninstall graphene-installer`

## Verifying and flashing GrapheneOS (manual URL path)

If automatic fetching can’t locate your device’s install ZIP (e.g., JS-rendered releases page), download from https://grapheneos.org/releases for your codename and verify:

- Example for Pixel 9 (tokay):
  - `curl -O https://releases.grapheneos.org/allowed_signers`
  - `curl -O https://releases.grapheneos.org/tokay-install-YYYYMMDDHH.zip`
  - `curl -O https://releases.grapheneos.org/tokay-install-YYYYMMDDHH.zip.sig`
  - Verify: `ssh-keygen -Y verify -f allowed_signers -I contact@grapheneos.org -n "factory images" -s tokay-install-YYYYMMDDHH.zip.sig < tokay-install-YYYYMMDDHH.zip`
  - Extract: `tar xvf tokay-install-YYYYMMDDHH.zip`
  - Flash: `cd tokay-install-YYYYMMDDHH && bash flash-all.sh`

The CLI also supports end-to-end provisioning afterwards: `graphene-installer provision --apk /path/OpenVPN.apk --ovpn /path/profile.ovpn --username <user>`

## GUIDE

For a comprehensive step-by-step guide (prep → unlock → flash → first boot → VPN → APN → relock), run:

- `graphene-installer --guide` (opens a pager) and see `GUIDE.md` in the repo
