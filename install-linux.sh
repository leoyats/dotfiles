#!/usr/bin/env bash
# Bazzite: apply the dotfiles, then install everything from ~/.Brewfile-linux.
# Put this repo in ~/.local/share/chezmoi and run it from there. Safe to re-run.
set -euo pipefail

info() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

[[ "$(uname -s)" == Linux ]] || die "This script is for Linux. On a Mac use install.sh."
[[ $EUID -ne 0 ]] || die "Run it as your normal user, without sudo."

HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
SOURCE="$HOME/.local/share/chezmoi"
[[ -d "$SOURCE" && "$HERE" == "$(cd -- "$SOURCE" && pwd -P)" ]] || die "Move this folder to $SOURCE first."

BREW=/home/linuxbrew/.linuxbrew/bin/brew
[[ -x "$BREW" ]] || die "Homebrew not found at $BREW. Bazzite sets it up on first boot: reboot and try again."
PREFIX="$("$BREW" --prefix)"
[[ -O "$PREFIX" ]] || die "Homebrew belongs to '$(stat -c %U "$PREFIX")'. Run this from that account."
export HOMEBREW_PREFIX="$PREFIX"
export PATH="$PATH:$PREFIX/bin:$PREFIX/sbin"   # after the system folders, like Bazzite does

if ! command -v chezmoi >/dev/null 2>&1; then
  info "Installing chezmoi..."
  "$BREW" install chezmoi
fi

info "Applying dotfiles (asks before overwriting files you changed)..."
chezmoi init
chezmoi apply --exclude=scripts

info "Installing apps and tools from ~/.Brewfile-linux..."
if ! "$BREW" bundle --file="$HOME/.Brewfile-linux"; then
  warn "Some entries failed. Run this script again to see which."
fi

# Again: delta in .gitconfig is switched on only when it's installed,
# and now the scripts in .chezmoiscripts can install Yazi plugins, Node.js and npm CLIs
info "Installing Yazi plugins, Node.js and npm CLIs..."
chezmoi apply || warn "Something failed, see above. To try again: chezmoi apply"

info "Done. Open Ghostty, then: gh auth login"
