#!/usr/bin/env bash
# Checks the repo without touching $HOME: syntax of the scripts and configs, then `chezmoi apply`
# into a temporary folder as macOS and as Linux. Needs chezmoi, shellcheck, zsh, git, python3 3.11+.
# Run it before a commit: .github/check.sh
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

step() { printf '\n== %s\n' "$*"; }
tmp="$(mktemp -d)"
trap 'rm -rf -- "${tmp:?}"' EXIT

step "Shell scripts"
shellcheck --severity=warning install.sh install-linux.sh .github/check.sh \
  dot_config/yazi/preview.sh dot_config/private_herdr/executable_review.sh private_dot_claude/modify_private_settings.json \
  private_dot_claude/modify_CLAUDE.md private_dot_claude/executable_statusline.sh
zsh -n dot_zshrc

for os in darwin linux; do
  step "chezmoi apply as $os"
  home="$tmp/$os"
  mkdir -p "$home/.config/chezmoi"
  printf '[data]\nname = "CI"\nemail = "ci@example.com"\n' > "$home/.config/chezmoi/chezmoi.toml"
  cz() {
    HOME="$home" chezmoi --source "$PWD" --destination "$home" \
      --override-data "{\"chezmoi\":{\"os\":\"$os\",\"homeDir\":\"$home\"}}" "$@"
  }
  cz apply --force --exclude=scripts
  [[ -z "$(cz status --exclude=scripts)" ]] || { echo "A second apply would change something"; exit 1; }

  git config --file "$home/.gitconfig" --list > /dev/null
  python3 -I - "$home" <<'PY'
import json, pathlib, sys, tomllib
for f in sorted(pathlib.Path(sys.argv[1]).rglob("*")):
    parse = {".toml": tomllib.loads, ".json": json.loads}.get(f.suffix)
    if parse and f.is_file():
        try:
            parse(f.read_text(encoding="utf-8"))
        except ValueError as e:
            sys.exit(f"{f}: {e}")
PY

  for script in .chezmoiscripts/*.tmpl; do
    cz execute-template < "$script" > "$tmp/script.sh"
    # Empty when the tool isn't installed here
    [[ ! -s "$tmp/script.sh" ]] || shellcheck --severity=warning "$tmp/script.sh"
  done
done

step "All good"
