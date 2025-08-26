#!/usr/bin/env bash
set -euo pipefail

# GrapheneOS Installer CLI bootstrap script
# - Checks prerequisites (python3/pipx, adb/fastboot, ssh-keygen)
# - Installs missing deps via common package managers (brew/apt/dnf/pacman/zypper)
# - Installs this project via pipx so `graphene-installer` is on PATH
#
# Usage: scripts/install.sh [--dry-run]

DRY_RUN=${1:-}
is_dry() { [[ "$DRY_RUN" == "--dry-run" ]]; }
run() { if is_dry; then echo "+ $*"; else eval "$*"; fi }

have() { command -v "$1" >/dev/null 2>&1; }

os=$(uname -s | tr '[:upper:]' '[:lower:]')
pkg_mgr=""
if have brew; then pkg_mgr=brew; fi
if have apt-get; then pkg_mgr=apt; fi
if have dnf; then pkg_mgr=dnf; fi
if have pacman; then pkg_mgr=pacman; fi
if have zypper; then pkg_mgr=zypper; fi

echo "Detected OS: $os, package manager: ${pkg_mgr:-none}"

need_pkgs=()

# Ensure python3
if ! have python3; then
  case "$pkg_mgr" in
    brew) need_pkgs+=(python) ;;
    apt) need_pkgs+=(python3 python3-venv python3-pip) ;;
    dnf) need_pkgs+=(python3 python3-pip) ;;
    pacman) need_pkgs+=(python python-pip) ;;
    zypper) need_pkgs+=(python3 python3-pip) ;;
    *) echo "python3 missing and no supported package manager found"; exit 1 ;;
  esac
fi

# Ensure pipx
if ! have pipx; then
  case "$pkg_mgr" in
    brew) need_pkgs+=(pipx) ;;
    apt) need_pkgs+=(pipx) ;;
    dnf) need_pkgs+=(pipx) ;;
    pacman) need_pkgs+=(python-pipx) ;;
    zypper) need_pkgs+=(pipx) ;;
    *) echo "pipx missing and no supported package manager found"; exit 1 ;;
  esac
fi

# Ensure adb/fastboot
if ! have adb || ! have fastboot; then
  case "$pkg_mgr" in
    brew) need_pkgs+=(android-platform-tools) ;;
    apt) need_pkgs+=(android-sdk-platform-tools) ;;
    dnf) need_pkgs+=(android-tools) ;;
    pacman) need_pkgs+=(android-tools) ;;
    zypper) need_pkgs+=(android-tools) ;;
    *) echo "adb/fastboot missing and no supported package manager found"; exit 1 ;;
  esac
fi

# Ensure ssh-keygen (OpenSSH) for signature verification
if ! have ssh-keygen; then
  case "$pkg_mgr" in
    brew) need_pkgs+=(openssh) ;;
    apt) need_pkgs+=(openssh-client) ;;
    dnf) need_pkgs+=(openssh-clients) ;;
    pacman) need_pkgs+=(openssh) ;;
    zypper) need_pkgs+=(openssh) ;;
    *) echo "ssh-keygen missing and no supported package manager found"; exit 1 ;;
  esac
fi

if ((${#need_pkgs[@]})); then
  echo "Installing prerequisites: ${need_pkgs[*]}"
  case "$pkg_mgr" in
    brew)
      run "brew update"
      for p in "${need_pkgs[@]}"; do run "brew install $p || true"; done
      ;;
    apt)
      run "sudo apt-get update"
      run "sudo apt-get install -y ${need_pkgs[*]}"
      ;;
    dnf)
      run "sudo dnf install -y ${need_pkgs[*]}"
      ;;
    pacman)
      run "sudo pacman -Sy --noconfirm ${need_pkgs[*]}"
      ;;
    zypper)
      run "sudo zypper --non-interactive install ${need_pkgs[*]}"
      ;;
    *) echo "Unsupported package manager for automatic installation"; exit 1 ;;
  esac
else
  echo "All prerequisites already satisfied."
fi

# Ensure pipx is usable and PATH is set
if have pipx; then
  run "pipx ensurepath"
  export PATH="$HOME/.local/bin:$PATH"
else
  echo "pipx still not found. Installing via pip as fallback."
  run "python3 -m pip install --user pipx"
  run "$HOME/.local/bin/pipx ensurepath"
  export PATH="$HOME/.local/bin:$PATH"
fi

# Install this project via pipx (from this repo directory)
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
echo "Installing graphene-installer CLI from: $REPO_ROOT"
run "pipx install --force $REPO_ROOT"

echo
echo "Installation complete. Ensure your PATH includes ~/.local/bin"
echo "You can now run: graphene-installer --help"
