#!/usr/bin/env bash
# Bootstrap a Mac (or a second macOS user on the same Mac):
#   Homebrew -> chezmoi (dotfiles) -> Brewfile (apps, CLI tools, zsh plugins)
# Homebrew is shared by every user of the Mac but owned by one of them. Only that
# user installs packages; other users just get the dotfiles and use the shared tools.
set -euo pipefail

GITHUB_USER="leoyats"

info() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }

[[ "$(uname -s)" == Darwin ]] || { warn "This script is for macOS. On Bazzite use install-linux.sh."; exit 1; }
[[ "$(uname -m)" == arm64 ]] || { warn "Apple Silicon only: the configs expect Homebrew in /opt/homebrew."; exit 1; }

# 0. Xcode Command Line Tools (git, clang). Homebrew needs them.
if ! xcode-select -p >/dev/null 2>&1; then
  info "Installing Xcode Command Line Tools..."
  xcode-select --install || true
  warn "Finish the Command Line Tools installer, then run this script again."
  exit 1
fi

# 1. Homebrew — look for an existing install first (it may belong to another user)
BREW=/opt/homebrew/bin/brew
if [[ ! -x "$BREW" ]]; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$("$BREW" shellenv)"

BREW_OWNER="$(stat -f %Su "$HOMEBREW_PREFIX")"
if [[ "$BREW_OWNER" == "$USER" ]]; then OWN_BREW=1; else OWN_BREW=0; fi
(( OWN_BREW )) || info "Homebrew belongs to '$BREW_OWNER': using the shared tools, not installing packages from this user."

# 2. Dotfiles via chezmoi (asks for your git name/email on the first run)
if ! command -v chezmoi >/dev/null 2>&1; then
  if (( OWN_BREW )); then
    brew install chezmoi
  else
    info "Installing chezmoi into ~/.local/bin..."
    sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"
    export PATH="$HOME/.local/bin:$PATH"
  fi
fi
if [[ -d "$HOME/.local/share/chezmoi/.git" ]]; then
  info "Updating dotfiles (chezmoi update)..."
  chezmoi update   # git pull + apply; asks before overwriting files you changed locally
else
  info "Initializing dotfiles from github.com/$GITHUB_USER/dotfiles..."
  chezmoi init --apply "$GITHUB_USER"
fi

# 3. Apps, CLI tools, zsh plugins, Starship
if (( OWN_BREW )); then
  info "Installing everything from ~/.Brewfile..."
  # On a new Mac npm packages wait for nvm's Node.js: without npm, brew bundle would install its own Node
  BUNDLE="$(mktemp)"
  if command -v npm >/dev/null 2>&1; then
    cp "$HOME/.Brewfile" "$BUNDLE"
  else
    grep -vE '^npm ' "$HOME/.Brewfile" > "$BUNDLE"
  fi
  if ! brew bundle --file="$BUNDLE"; then
    warn "Some Brewfile entries failed. Run 'brew bundle --file=~/.Brewfile' again to see which."
  fi
  rm -f "$BUNDLE"
else
  info "Checking that the shared Homebrew has everything from ~/.Brewfile..."
  # Only what Homebrew shares: npm and Cargo packages are per user, mas needs the owner.
  SHARED_BREWFILE="$(mktemp)"
  grep -E '^(tap|brew|cask) ' "$HOME/.Brewfile" > "$SHARED_BREWFILE"
  if ! brew bundle check --file="$SHARED_BREWFILE" --no-upgrade >/dev/null 2>&1; then
    warn "Some shared apps or tools are missing. Log in as '$BREW_OWNER' and run: brew bundle --file=~/.Brewfile"
  fi
  rm -f "$SHARED_BREWFILE"
fi

# 4. Re-apply: some configs switch features on only when the tool is installed (e.g. delta in git)
chezmoi apply

# 5. Yazi plugins (per user; the list is in ~/.config/yazi/package.toml)
if command -v ya >/dev/null 2>&1; then
  info "Installing Yazi plugins..."
  ya pkg install || warn "Run 'ya pkg install' by hand."
fi

info "Done. Open Ghostty, then:"
echo "  nvm install --lts"
(( OWN_BREW )) && echo "  brew bundle --file=~/.Brewfile   # global npm packages"
echo "  gh auth login"
