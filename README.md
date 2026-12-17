# 💻 leoyats' Dotfiles 🚀

![macOS](https://img.shields.io/badge/OS-macOS-000000?style=for-the-badge&logo=apple)
![Shell](https://img.shields.io/badge/Shell-Zsh-blue?style=for-the-badge&logo=zsh)
![Terminal](https://img.shields.io/badge/Terminal-Ghostty-black?style=for-the-badge)
![Package Manager](https://img.shields.io/badge/Managed%20by-Homebrew-ffde00?style=for-the-badge&logo=homebrew)

My personal development environment for **macOS** (Apple Silicon).
One command takes a fresh Mac to a working setup: CLI tools, GUI apps and editor config, all managed with Homebrew and kept in sync with chezmoi.

---

## 🛠 Tech Stack

| Category | Tool | Description |
| :--- | :--- | :--- |
| **Bootstrap** | [`install.sh`](install.sh) | Installs Homebrew, applies dotfiles, runs the Brewfile |
| **Dotfiles** | [chezmoi](https://www.chezmoi.io/) | Tracks and syncs configs |
| **Packages** | [Homebrew](https://brew.sh) | Formulae and casks from `~/.Brewfile` |
| **Terminal** | [Ghostty](https://ghostty.org/) | Tokyo Night, follows macOS light/dark mode |
| **Editor** | [Zed](https://zed.dev/) | Local models via LM Studio |
| **Shell** | Plain Zsh (no framework) | autosuggestions & syntax highlighting from Homebrew, zoxide, fzf, Oh My Zsh–style git aliases |
| **Prompt** | [Starship](https://starship.rs/) | Two-line Tokyo Night prompt, config in `~/.config/starship.toml` |
| **File manager** | [Yazi](https://yazi-rs.github.io/) | Terminal file manager with image/video/PDF previews |
| **Monitoring** | [btop](https://github.com/aristocratos/btop) | System resource monitor |

---

## 🚀 Quick start (fresh Mac)

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/leoyats/dotfiles/main/install.sh)"
```

The script is safe to re-run: it skips whatever is already installed.

## 🔁 Everyday use

```bash
chezmoi edit ~/.zshrc        # edit a tracked file (source copy)
chezmoi add ~/.config/foo    # start tracking a new config
chezmoi diff                 # see what apply would change
chezmoi apply                # write changes to $HOME
chezmoi cd                   # jump to the repo, then commit & push

brew bundle --file=~/.Brewfile                     # install anything missing
brew bundle cleanup --file=~/.Brewfile             # list what's installed but not in the Brewfile
brew bundle dump --file=~/.Brewfile --force --describe   # regenerate from what's installed
```

## 📁 What's tracked

`.zshrc`, `.gitconfig`, `.Brewfile`, and under `~/.config`: `starship.toml`, `ghostty`, `zed`, `git`, `yazi`, `btop`, `linearmouse`.
`dot_wezterm.lua` is kept in the repo as an archive and is not applied (see `.chezmoiignore`).
