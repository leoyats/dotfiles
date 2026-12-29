# 💻 leoyats' Dotfiles 🚀

![macOS](https://img.shields.io/badge/OS-macOS-000000?style=for-the-badge&logo=apple)
![Shell](https://img.shields.io/badge/Shell-Zsh-blue?style=for-the-badge&logo=zsh)
![Terminal](https://img.shields.io/badge/Terminal-Ghostty-black?style=for-the-badge)
![Package Manager](https://img.shields.io/badge/Managed%20by-Homebrew-ffde00?style=for-the-badge&logo=homebrew)

My personal development environment for **macOS** (Apple Silicon).
One command takes a fresh Mac to a working setup: CLI tools, GUI apps and configs, installed with Homebrew and kept in sync with chezmoi.

---

## 🛠 Tech Stack

| Category | Tool | Description |
| :--- | :--- | :--- |
| **Bootstrap** | [`install.sh`](install.sh) | Installs Homebrew, applies dotfiles, runs the Brewfile |
| **Dotfiles** | [chezmoi](https://www.chezmoi.io/) | Tracks and syncs configs |
| **Packages** | [Homebrew](https://brew.sh) | Formulae, casks, Mac App Store apps and global npm packages from `~/.Brewfile` |
| **Terminal** | [Ghostty](https://ghostty.org/) | Tokyo Night, follows macOS light/dark mode |
| **Editor** | [Zed](https://zed.dev/) | `$EDITOR`; local models via LM Studio, Claude as an external agent |
| **IDE** | [WebStorm](https://www.jetbrains.com/webstorm/) | Installed into `~/Applications`; settings aren't tracked here |
| **Shell** | Plain Zsh (no framework) | autosuggestions & syntax highlighting from Homebrew, zoxide, fzf, lazy-loaded nvm, Oh My Zsh–style git aliases |
| **Prompt** | [Starship](https://starship.rs/) | Two-line Tokyo Night prompt, config in `~/.config/starship.toml` |
| **Git** | [delta](https://github.com/dandavison/delta) + [gh](https://cli.github.com/) | Highlighted diffs (two columns on wide windows), GitHub login, SSH commit signing |
| **Git UI** | [lazygit](https://github.com/jesseduffield/lazygit) | `lg`: browse changes file by file, stage, commit, push; diffs rendered by delta or difftastic |
| **CLI** | [bat](https://github.com/sharkdp/bat), [fd](https://github.com/sharkdp/fd), [ripgrep](https://github.com/BurntSushi/ripgrep), [yt-dlp](https://github.com/yt-dlp/yt-dlp) | Everyday file viewing, search and downloads |
| **File manager** | [Yazi](https://yazi-rs.github.io/) | Terminal file manager with image, video, PDF, Markdown and SVG previews |
| **Monitoring** | [btop](https://github.com/aristocratos/btop) | System resource monitor |

---

## 🚀 Quick start (fresh Mac)

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/leoyats/dotfiles/main/install.sh)"
```

The script is safe to re-run: it skips whatever is already installed.
Sign in to the App Store first, otherwise the `mas` apps in the Brewfile can't be installed.

What the script doesn't do:

1. Install the Yazi plugins: `ya pkg install`.
2. Log in to GitHub: `gh auth login`.
3. Add an SSH key. Once it's in `~/.ssh`, run `chezmoi apply` to switch on commit signing.
4. Install Node.js. nvm comes from Homebrew, but the first version has to be installed by hand;
   the second `brew bundle` then adds the global npm packages:

   ```bash
   nvm install --lts      # in a new terminal window
   brew bundle --file=~/.Brewfile
   ```

## 👥 Second macOS user on the same Mac (e.g. work profile)

Log in as that user and run the same one-liner. Homebrew and the apps in `/Applications` are shared by the whole Mac,
so the script only sets up the dotfiles:

- asks once for the **git name and email** for this user (stored in `~/.config/chezmoi/chezmoi.toml`);
- uses the shared Homebrew without installing anything (packages are installed from the account that owns `/opt/homebrew`);
- `.zshrc` puts Homebrew on `PATH` by itself and trusts its completions even though another user owns them.

Not synced on purpose: `gh auth login` and SSH keys, set them up per user.
Yazi plugins, Node.js versions and WebStorm (it lives in `~/Applications`) are per user too.
So is the MesloLGS NF font; to share it, run once from the Homebrew owner's account:
`sudo cp ~/Library/Fonts/MesloLGS* /Library/Fonts/`.
To pull later changes: `chezmoi update`.

## 🔁 Everyday use

```bash
chezmoi edit ~/.zshrc        # edit a tracked file (source copy)
chezmoi add ~/.config/foo    # start tracking a new config
chezmoi status               # list files that differ from the repo
chezmoi re-add ~/.Brewfile   # copy a file edited in $HOME back to the repo (not for templates)
chezmoi diff                 # see what apply would change
chezmoi apply                # write changes to $HOME
chezmoi cd                   # jump to the repo, then commit & push

brewup                                             # alias: install missing, upgrade everything, clean up
brew bundle --file=~/.Brewfile                     # install anything missing
brew bundle cleanup --file=~/.Brewfile             # list what's installed but not in the Brewfile
brew bundle dump --file=~/.Brewfile --force        # regenerate from what's installed
```

After a `dump`, check that WebStorm's `appdir` is still `~/Applications` (Homebrew may write another
user's folder there), then run `chezmoi re-add ~/.Brewfile` and commit.

Machine-specific or secret shell settings go in `~/.zshrc.local`: `.zshrc` loads it, chezmoi doesn't track it.

## ⌨️ Terminal cheat sheet

| Command | What it does |
| :--- | :--- |
| `lg` | lazygit: changed files on the left, the selected file's diff on the right |
| `gd` / `gds` | Unstaged / staged diff in delta; `n` / `N` jump between files, `q` quits |
| `y` | Yazi; on exit the shell stays in the folder you left it in |
| `z <name>` / `zi` | Jump to a folder you've visited / pick it from a list |
| `z <text>` + `Tab` | Pick from matching folders here and ones you've visited |
| `Ctrl-R` / `Ctrl-T` | fzf: search history / insert a file path |
| `Esc Esc` | Add or remove `sudo` at the start of the line |

Main keys in Yazi (`y`):

| Key | Action |
| :--- | :--- |
| `Enter` | Enter the folder, or open every selected file |
| `T` | Preview on the whole window / back |
| `p` | Paste into the hovered folder (or here, if a file is hovered) |
| `C` | Compress the selected files: type a name before `.zip` |
| `g` then `p` / `.` | Go to Projects / dotfiles |

Images in Yazi:

| Key | Action |
| :--- | :--- |
| `i` then `f` / `w` / `h` / `o` | Fit the whole image / fill the width / fill the height / original size |
| `=` or `+` / `-` / `0` | Zoom in / zoom out / reset (`-` on other files still makes a symlink) |
| `Shift` + arrows, `J` / `K` | Move around an enlarged image |

Main keys in `lg`:

| Key | Action |
| :--- | :--- |
| `Space` | Stage or unstage the selected file |
| `Enter` | Open the file to stage single changes (`a` switches to lines, `Esc` goes back) |
| `c` / `A` | Commit / amend the last commit |
| `P` / `p` | Push / pull |
| `1`–`5` | Switch panels: status, files, branches, commits, stash |
| `d` | Discard changes (`z` won't bring uncommitted ones back) |
| `Ctrl-N` (files) | Conventional commit from a menu: type → scope → message |
| `Ctrl-F`, then `A` | Find the commit your change belongs to and amend it |
| `Ctrl-V` / `X` (branches) | Check out a GitHub PR / delete local branches whose remote is gone |
| `z` / `Z` | Undo / redo (commits and branches) |
| `\|` | Switch the diff between delta and difftastic |
| `?` / `q` | All keys for the current panel / quit |

Diffs use two columns when there are at least 130 characters of width; to change that, edit `side-by-side`
with `chezmoi edit ~/.gitconfig`.

## 📁 What's tracked

`.zshrc`, `.gitconfig` (template: name/email per user; delta and SSH commit signing switch on when installed / when a key exists), `.Brewfile`, and under `~/.config`: `starship.toml`, `ghostty`, `zed`, `git`, `yazi` (+ `package.toml` with plugins), `btop`, `bat`, `ripgrep`, `lazygit`, `yt-dlp`, `linearmouse`.

Yazi plugins (git status, smart-enter, full-border, chmod, toggle-pane, piper, smart-paste) aren't stored in the repo, only listed in `package.toml`.
The exception is `image-view`, our own plugin: it lives in `dot_config/yazi/plugins/image-view.yazi`.
