#!/bin/sh
# ~/.claude/CLAUDE.md: only the rule about deleting is managed here, the rest of the file is yours.
# chezmoi gives us the current file on stdin and saves what we print.
current=$(cat)
if [ -n "$current" ]; then printf '%s\n' "$current"; fi
case "$current" in
  *'with `trash`, not `rm`'*) ;;
  *)
    if [ -n "$current" ]; then echo; fi
    cat <<'EOF'
## Deleting files

Delete files and folders with `trash`, not `rm`, so they can be restored: `trash PATH`, without `-r` or `-f`.
`rm` is fine only for temporary files you created yourself and for what a command recreates (`node_modules`, `dist`).
EOF
    ;;
esac
