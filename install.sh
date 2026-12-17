#!/usr/bin/env bash
# Bootstrap a fresh Mac: Homebrew -> Oh My Zsh + p10k + plugins -> chezmoi -> Brewfile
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

# 2. Oh My Zsh + Powerlevel10k + plugins (the .zshrc depends on them)
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  info "Installing Oh My Zsh..."
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

clone_if_missing() { # <repo> <dest>
  if [[ ! -d "$2" ]]; then
    info "Cloning $1..."
    git clone --depth=1 "https://github.com/$1.git" "$2"
  fi
}
clone_if_missing romkatv/powerlevel10k              "$ZSH_CUSTOM/themes/powerlevel10k"
clone_if_missing zsh-users/zsh-autosuggestions      "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
clone_if_missing zsh-users/zsh-syntax-highlighting  "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

# 3. Dotfiles via chezmoi
command -v chezmoi >/dev/null 2>&1 || brew install chezmoi
if [[ -d "$HOME/.local/share/chezmoi/.git" ]]; then
  info "Updating dotfiles (chezmoi update)..."
  chezmoi update   # git pull + apply; asks before overwriting files you changed locally
else
  info "Initializing dotfiles from github.com/$GITHUB_USER/dotfiles..."
  chezmoi init --apply "$GITHUB_USER"
fi

# 4. Apps, CLI tools, VS Code extensions
info "Installing everything from ~/.Brewfile..."
if ! brew bundle --file="$HOME/.Brewfile"; then
  warn "Some Brewfile entries failed. Run 'brew bundle --file=~/.Brewfile' again to see which."
fi

info "Done. Open a new terminal window to load the new shell config."
