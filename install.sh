#!/usr/bin/env bash
# Bootstrap a fresh Mac: Homebrew -> chezmoi (dotfiles) -> Brewfile (apps, CLI tools, zsh plugins)
set -euo pipefail

GITHUB_USER="leoyats"

info() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }

# 0. Xcode Command Line Tools (git, clang). Homebrew needs them.
if ! xcode-select -p >/dev/null 2>&1; then
  info "Installing Xcode Command Line Tools..."
  xcode-select --install || true
  warn "Finish the Command Line Tools installer, then run this script again."
  exit 1
fi

# 1. Homebrew
if ! command -v brew >/dev/null 2>&1; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
# Put brew on PATH for this session (Apple Silicon or Intel)
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# 2. Dotfiles via chezmoi
command -v chezmoi >/dev/null 2>&1 || brew install chezmoi
if [[ -d "$HOME/.local/share/chezmoi/.git" ]]; then
  info "Updating dotfiles (chezmoi update)..."
  chezmoi update   # git pull + apply; asks before overwriting files you changed locally
else
  info "Initializing dotfiles from github.com/$GITHUB_USER/dotfiles..."
  chezmoi init --apply "$GITHUB_USER"
fi

# 3. Apps, CLI tools, zsh plugins, Starship
info "Installing everything from ~/.Brewfile..."
if ! brew bundle --file="$HOME/.Brewfile"; then
  warn "Some Brewfile entries failed. Run 'brew bundle --file=~/.Brewfile' again to see which."
fi

info "Done. Open a new terminal window to load the new shell config."
