<div align="center">

# leoyats/dotfiles

One command from a fresh Mac or Bazzite PC to a working setup

![macOS](https://img.shields.io/badge/macOS-Apple%20Silicon-7aa2f7?style=flat-square&logo=apple&logoColor=white)
![Bazzite](https://img.shields.io/badge/Bazzite-KDE%20Plasma-7dcfff?style=flat-square&logo=linux&logoColor=white)
![Zsh](https://img.shields.io/badge/Zsh-no%20framework-9ece6a?style=flat-square&logo=zsh&logoColor=white)
![Ghostty](https://img.shields.io/badge/Ghostty-Tokyo%20Night-bb9af7?style=flat-square)
![chezmoi](https://img.shields.io/badge/chezmoi-%2B%20Homebrew-e0af68?style=flat-square)

[Quick start](#quick-start) · [Stack](#stack) · [macOS vs Bazzite](#macos-vs-bazzite) · [Second user](#second-user) · [Everyday use](#everyday-use) · [Cheat sheet](#cheat-sheet) · [What's tracked](#whats-tracked)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/lazygit-dark.png">
  <img src="assets/lazygit-light.png" alt="lazygit with a delta diff, Tokyo Night colors" width="820">
</picture>

</div>

CLI tools, GUI apps and configs for **macOS** (Apple Silicon) and **Bazzite** (KDE, x86_64), installed with Homebrew
(plus Flathub on Bazzite) and kept in sync with chezmoi. One repo, one branch: the differences live inside the files.
Terminal colors follow the system light/dark mode.

## Quick start

Both scripts are safe to re-run: they skip whatever is already installed.

### macOS

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/leoyats/dotfiles/main/install.sh)"
```

> [!NOTE]
> Sign in to the App Store first, otherwise the `mas` apps in the Brewfile can't be installed.

What the script doesn't do:

1. Log in to GitHub: `gh auth login`.
2. Add an SSH key. Once it's in `~/.ssh`, run `chezmoi apply` to switch on commit signing.

### Bazzite

In the default terminal (Ptyxis):

```bash
git clone https://github.com/leoyats/dotfiles ~/.local/share/chezmoi
bash ~/.local/share/chezmoi/install-linux.sh
```

It uses the Homebrew that comes with Bazzite and never touches the system image (no `rpm-ostree`).
Yazi plugins, Node.js and the npm CLIs are installed too. Then, in Ghostty: `gh auth login`.

An SSH key works as on macOS: once it's in `~/.ssh`, run `chezmoi apply` to switch on commit signing.

> [!NOTE]
> Ghostty and Claude Desktop come from `ublue-os/experimental-tap`, a staging tap without support.
> If one of them breaks, look there first.

## Stack

| Area | Tools |
| :--- | :--- |
| **Setup** | [chezmoi](https://www.chezmoi.io/) · [Homebrew](https://brew.sh) · [`install.sh`](install.sh) · [`install-linux.sh`](install-linux.sh) |
| **Terminal** | [Ghostty](https://ghostty.org/) · Zsh · [Starship](https://starship.rs/) |
| **Git** | [lazygit](https://github.com/jesseduffield/lazygit) · [delta](https://github.com/dandavison/delta) · [difftastic](https://github.com/Wilfred/difftastic) · [mergiraf](https://mergiraf.org/) · [gh](https://cli.github.com/) |
| **Files & search** | [Yazi](https://yazi-rs.github.io/) · [fzf](https://github.com/junegunn/fzf) · [zoxide](https://github.com/ajeetdsouza/zoxide) · [fd](https://github.com/sharkdp/fd) · [ripgrep](https://github.com/BurntSushi/ripgrep) · [bat](https://github.com/sharkdp/bat) |
| **Editors** | [Zed](https://zed.dev/) · [WebStorm](https://www.jetbrains.com/webstorm/) (macOS) |

<details>
<summary>What each tool does here</summary>

| Category | Tool | Description |
| :--- | :--- | :--- |
| **Bootstrap** | [`install.sh`](install.sh), [`install-linux.sh`](install-linux.sh) | Applies dotfiles, runs the Brewfile; on macOS installs Homebrew first |
| **Dotfiles** | [chezmoi](https://www.chezmoi.io/) | Tracks and syncs configs |
| **Packages** | [Homebrew](https://brew.sh) | Formulae, casks, Mac App Store apps and Cargo packages from `~/.Brewfile`; on Bazzite, formulae, casks and Flatpaks from `~/.Brewfile-linux` |
| **Terminal** | [Ghostty](https://ghostty.org/) | Tokyo Night, follows the system light/dark mode |
| **Editor** | [Zed](https://zed.dev/) | `$EDITOR`; Tokyo Night; Claude as an external agent |
| **IDE** | [WebStorm](https://www.jetbrains.com/webstorm/) | macOS only. Installed into `~/Applications`; settings aren't tracked here |
| **Shell** | Plain Zsh (no framework) | autosuggestions & syntax highlighting from Homebrew, zoxide, fzf, Oh My Zsh–style git aliases |
| **Node.js** | [mise](https://mise.jdx.dev/) | Node, pnpm and global npm CLIs from `~/.config/mise/config.toml`; follows a project's `.nvmrc` |
| **Prompt** | [Starship](https://starship.rs/) | Folder and git branch in one pill, the rest as quiet text; exit code and duration on the right; in Claude Code a second pill with the model, context and plan limits |
| **Git** | [delta](https://github.com/dandavison/delta) + [gh](https://cli.github.com/) | Highlighted diffs (two columns on wide windows), GitHub login, SSH commit signing |
| **Merging** | [mergiraf](https://mergiraf.org/) | Resolves conflicts by syntax in code, JSON, YAML and TOML; `mergiraf=0 git …` switches it off for one command |
| **Git UI** | [lazygit](https://github.com/jesseduffield/lazygit) | `lg`: browse changes file by file, stage, commit, push; diffs rendered by delta or difftastic |
| **Agents** | [Herdr](https://herdr.dev/) | Runs several Claude Code sessions side by side, one workspace per project; Tokyo Night, follows the system light/dark mode |
| **CLI** | [bat](https://github.com/sharkdp/bat), [fd](https://github.com/sharkdp/fd), [ripgrep](https://github.com/BurntSushi/ripgrep), [yt-dlp](https://github.com/yt-dlp/yt-dlp) | Everyday file viewing, search and downloads |
| **File manager** | [Yazi](https://yazi-rs.github.io/) | Terminal file manager with previews: images, video, PDF, Markdown, Office files, EPUB, Jupyter, CSV, SQLite, music info |
| **Monitoring** | [btop](https://github.com/aristocratos/btop) | System resource monitor |

</details>

## macOS vs Bazzite

| | macOS | Bazzite |
| :--- | :--- | :--- |
| **Install script** | `install.sh` | `install-linux.sh` |
| **Package list** | `~/.Brewfile` | `~/.Brewfile-linux` |
| **GUI apps** | casks, App Store | Flathub, a few casks |
| **zsh** | login shell | started by Ghostty and Zed, the login shell stays bash |
| **Homebrew on `PATH`** | before the system folders | after them, so it can't replace things like `dbus` |
| **Mouse** | LinearMouse config | KDE System Settings, not tracked |
| **`metrocity`** | Cargo, updated by `brewup` | not in the list, install it by hand |

What the Bazzite image or KDE already has isn't in `~/.Brewfile-linux`: btop, fastfetch, glow, Podman, Steam,
and Dolphin, Ark, Gwenview, Haruna, Okular, Spectacle, KRunner in place of their macOS counterparts.

How the difference is written down:

- templates (`*.tmpl`) check `.chezmoi.os`: `.gitconfig`, `ghostty/config`, `starship.toml`, `yazi/keymap.toml`, `herdr`;
- `.zshrc` checks `$OSTYPE`, `yazi.toml` uses `for = "macos"` / `for = "linux"`;
- `.chezmoiignore` skips the files of the other system.

`.chezmoiscripts` run by themselves when their list changes: `brew bundle`, `ya pkg install`, `mise install`, `herdr plugin install`.

## Second user

### macOS

For example, a work profile on the same Mac.
Log in as that user and run the same one-liner. Homebrew and the apps in `/Applications` are shared by the whole Mac,
so the script only sets up the dotfiles:

- asks once for the **git name and email** for this user (stored in `~/.config/chezmoi/chezmoi.toml`);
- uses the shared Homebrew without installing anything (packages are installed from the account that owns `/opt/homebrew`);
- `.zshrc` puts Homebrew on `PATH` by itself and trusts its completions even though another user owns them.

Not synced on purpose: `gh auth login` and SSH keys, set them up per user.
Yazi plugins, Node.js and npm CLIs, Cargo packages (`cargo install metrocity`) and WebStorm (it lives in `~/Applications`) are per user too.
So is the MesloLGS Nerd Font; to share it, run once from the Homebrew owner's account:
`sudo cp ~/Library/Fonts/MesloLGSNerdFont-* /Library/Fonts/`.
To pull later changes: `chezmoi update`.

### Bazzite

Homebrew belongs to the first user, and `install-linux.sh` stops for anyone else. The tools are shared, so apply only the configs:
`chezmoi init --apply leoyats/dotfiles`, then in Ghostty `chezmoi apply` and `gh auth login`.
The MesloLGS Nerd Font is per user: copy it to `~/.local/share/fonts`.

## Everyday use

```bash
chezmoi edit ~/.zshrc        # edit a tracked file (source copy)
chezmoi add ~/.config/foo    # start tracking a new config
chezmoi status               # list files that differ from the repo
chezmoi re-add ~/.Brewfile   # copy a file edited in $HOME back to the repo (not for templates)
chezmoi diff                 # see what apply would change
chezmoi apply                # write changes to $HOME; installs new Brewfile entries, Yazi plugins, npm CLIs
chezmoi cd                   # jump to the repo, then commit & push

ujust update                                       # Bazzite only: the system, Flatpaks and Homebrew
brewup                                             # install missing, upgrade everything (Node and npm CLIs too), clean up
mise use -g npm:<package>                          # add a global npm CLI, then: chezmoi re-add ~/.config/mise/config.toml
brew bundle --file=~/.Brewfile                     # install anything missing
brew bundle cleanup --file=~/.Brewfile             # list extras, then asks to remove them (answer n to keep)
brew bundle dump --file=~/.Brewfile --force        # regenerate from what's installed
```

> [!IMPORTANT]
> After a `dump`, check that WebStorm's `appdir` is still `~/Applications` (Homebrew may write another
> user's folder there), then run `chezmoi re-add ~/.Brewfile` and commit.

On Bazzite use `~/.Brewfile-linux` in these commands; `brewup` picks the right file by itself.
`.gitconfig`, `ghostty/config`, `starship.toml`, `yazi/keymap.toml` and `herdr/config.toml` are templates: change them with `chezmoi edit`, not `re-add`.

> [!CAUTION]
> Don't run `brew bundle cleanup` on Bazzite: it can offer to remove the Flatpaks that come with the system,
> because they aren't in `~/.Brewfile-linux`.

`.github/check.sh` checks the scripts and applies the repo to a temporary folder as both systems. GitHub Actions runs it
on every push, plus gitleaks for secrets in the history.

Machine-specific or secret settings go in `~/.zshrc.local` (loaded by `.zshrc`) and `~/.gitconfig.local`
(included by `.gitconfig`): chezmoi doesn't track them.

## Cheat sheet

| Command | What it does |
| :--- | :--- |
| `lg` | lazygit: changed files on the left, the selected file's diff on the right |
| `gd` / `gds` | Unstaged / staged diff in delta; <kbd>n</kbd> / <kbd>N</kbd> jump between files, <kbd>q</kbd> quits |
| `y` | Yazi; on exit the shell stays in the folder you left it in |
| `z <name>` / `zi` | Jump to a folder you've visited / pick it from a list |
| `z <text>` + <kbd>Tab</kbd> | Pick from matching folders here and ones you've visited |
| <kbd>Ctrl</kbd>+<kbd>R</kbd> / <kbd>Ctrl</kbd>+<kbd>T</kbd> | fzf: search history / insert a file path |
| <kbd>Esc</kbd> <kbd>Esc</kbd> | Add or remove `sudo` at the start of the line |

<details>
<summary><b>Yazi keys</b></summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/yazi-dark.png">
  <img src="assets/yazi-light.png" alt="Yazi previewing install.sh" width="820">
</picture>

| Key | Action |
| :--- | :--- |
| <kbd>Enter</kbd> | Enter the folder, or open every selected file |
| <kbd>T</kbd> | Preview on the whole window / back |
| <kbd>p</kbd> | Paste into the hovered folder (or here, if a file is hovered) |
| <kbd>C</kbd> | Compress the selected files: type a name before `.zip` |
| <kbd>g</kbd> then <kbd>p</kbd> / <kbd>.</kbd> | Go to Projects / dotfiles |

Images:

| Key | Action |
| :--- | :--- |
| <kbd>i</kbd> then <kbd>f</kbd> / <kbd>w</kbd> / <kbd>h</kbd> / <kbd>o</kbd> | Fit the whole image / fill the width / fill the height / original size |
| <kbd>=</kbd> or <kbd>+</kbd> / <kbd>-</kbd> / <kbd>0</kbd> | Zoom in / zoom out / reset (<kbd>-</kbd> on other files still makes a symlink) |
| <kbd>Shift</kbd> + arrows, <kbd>J</kbd> / <kbd>K</kbd> | Move around an enlarged image |

</details>

<details>
<summary><b>Herdr keys</b></summary>

Press <kbd>Ctrl</kbd>+<kbd>B</kbd>, let go, then:

| Key | Action |
| :--- | :--- |
| <kbd>t</kbd> | Jump to a project or agent; on macOS <kbd>Alt</kbd>+<kbd>Enter</kbd> there opens a folder with Claude, lazygit and a shell in tabs |
| <kbd>a</kbd> | Back to the previous project (macOS) |
| <kbd>Alt</kbd>+<kbd>1</kbd>–<kbd>9</kbd> | Jump to an agent by its number |
| <kbd>o</kbd> | Open what the last notification was about |
| <kbd>d</kbd> | Review the agent's diff |
| <kbd>y</kbd> / <kbd>Alt</kbd>+<kbd>G</kbd> | Yazi / lazygit |
| <kbd>Shift</kbd>+<kbd>G</kbd> | New git worktree with the same three tabs |
| <kbd>q</kbd> / <kbd>?</kbd> | Leave, the agents keep working / all keys |

Plugins are pinned to a commit in `.chezmoiscripts/run_onchange_after_4-herdr-plugins.sh.tmpl`: they run without a sandbox,
so read the changes before moving a pin.

</details>

<details>
<summary><b>lazygit keys</b></summary>

| Key | Action |
| :--- | :--- |
| <kbd>Space</kbd> | Stage or unstage the selected file |
| <kbd>Enter</kbd> | Open the file to stage single changes (<kbd>a</kbd> switches to lines, <kbd>Esc</kbd> goes back) |
| <kbd>c</kbd> / <kbd>A</kbd> | Commit / amend the last commit |
| <kbd>P</kbd> / <kbd>p</kbd> | Push / pull |
| <kbd>1</kbd>–<kbd>5</kbd> | Switch panels: status, files, branches, commits, stash |
| <kbd>d</kbd> | Discard changes (<kbd>z</kbd> won't bring uncommitted ones back) |
| <kbd>Ctrl</kbd>+<kbd>N</kbd> (files) | Conventional commit from a menu: type → scope → message |
| <kbd>Ctrl</kbd>+<kbd>F</kbd>, then <kbd>A</kbd> | Find the commit your change belongs to and amend it |
| <kbd>Ctrl</kbd>+<kbd>V</kbd> / <kbd>X</kbd> (branches) | Check out a GitHub PR / delete local branches whose remote is gone |
| <kbd>z</kbd> / <kbd>Z</kbd> | Undo / redo (commits and branches) |
| <kbd>&#124;</kbd> | Switch the diff between delta and difftastic |
| <kbd>?</kbd> / <kbd>q</kbd> | All keys for the current panel / quit |

Diffs use two columns when there are at least 130 characters of width; to change that, edit `side-by-side`
with `chezmoi edit ~/.gitconfig`.

</details>

## What's tracked

`.zshrc`, `.gitconfig` (template: name/email per user; delta, mergiraf and SSH commit signing switch on when installed / when a key exists), `.Brewfile` (macOS) or `.Brewfile-linux` (Bazzite), and under `~/.config`: `starship.toml`, `ghostty`, `zed`, `git`, `yazi` (+ `package.toml` with plugins, `preview.sh`), `glow` (Markdown colors), `mise` (Node.js, npm CLIs), `btop`, `bat`, `ripgrep`, `lazygit`, `herdr` (+ its plugins' settings), `yt-dlp`, `linearmouse` (macOS).
In `~/.claude/settings.json` only the status line (`statusline.sh`) is managed, Claude Code keeps the rest of the file itself.
In `~/.claude/CLAUDE.md` only the rule to delete with `trash` instead of `rm`, the rest of the file is yours.

Yazi plugins (git status, smart-enter, full-border, chmod, toggle-pane, piper, smart-paste) aren't stored in the repo, only listed in `package.toml`.
The exception is `image-view`, our own plugin: it lives in `dot_config/yazi/plugins/image-view.yazi`.
