#!/bin/sh
# ~/.config/yazi/preview.sh <kind> <file> — text previews for Yazi, called through piper (see yazi.toml).
# piper sets $w (pane width) and $t (dark, light or auto). Only stdout matters: piper shows any
# stderr output instead of the preview, so errors are silenced and the file type is shown instead.
exec 2>/dev/null </dev/null
kind=$1 file=$2
: "${w:=80}" "${t:=auto}"
export CLICOLOR_FORCE=1 COLORTERM=truecolor

has() { command -v "$1" >/dev/null; }
bold() { printf '\033[1;34m%s\033[0m\n' "$1"; }

# Markdown → glow with our Tokyo Night style (without glow: bat)
md() {
  if has glow; then
    style=$HOME/.config/glow/tokyo-night-dark.json
    [ "$t" = light ] && style=$HOME/.config/glow/tokyo-night-light.json
    [ -r "$style" ] || style=$t
    glow -w="$w" -s="$style" - <"$1"   # through stdin: by name glow would show .mdx as code
  else
    bat -p --color=always -l md "$1"
  fi
}

# Anything pandoc reads → Markdown → glow. The Markdown is cached: Yazi runs this again on every scroll.
doc() {
  has pandoc || { info; echo; echo 'For a text preview: brew install pandoc'; return; }
  [ "$(wc -c <"$file")" -lt 20000000 ] || { info; echo; echo 'Over 20 MB: too slow to preview'; return; }
  dir=${XDG_CACHE_HOME:-$HOME/.cache}/yazi-preview
  mkdir -p "$dir"
  # path, size and exact time in the name: an edited file gets a new one (GNU stat on Linux, BSD stat on macOS)
  id=$(stat -Lc '%n %s %.Y' -- "$file" || stat -Lf '%N %z %Fm' -- "$file")
  out=$dir/$(printf %s "$id" | cksum | tr ' ' -).md
  if [ ! -s "$out" ]; then
    find "$dir" -type f -mtime +7 -delete
    pandoc --sandbox -f "$1" -t gfm-raw_html --wrap=none -- "$file" | head -n 2000 >"$out.$$" && mv -f "$out.$$" "$out"
    rm -f "$out.$$"
  fi
  if [ -s "$out" ]; then md "$out"; else info; fi
}

info() { file -bL -- "$file"; }

case $kind in
  md)   md "$file" ;;
  docx | odt | rtf | epub | fb2 | ipynb | pptx | xlsx | rst | org) doc "$kind" ;;

  csv)  # columns lined up, first 200 rows; the separator is the most frequent of , ; Tab | in the first line
    python3 -I -c '
import csv, itertools, sys, unicodedata
path, width = sys.argv[1], int(sys.argv[2])
wide = lambda s: sum(2 if unicodedata.east_asian_width(c) in "WF" else not unicodedata.combining(c) for c in s)
with open(path, encoding="utf-8-sig", errors="replace", newline="") as f:
    first = f.readline(); f.seek(0)
    sep = max(",;\t|", key=first.count)
    rows = [[" ".join(c.split()) for c in r] for r in itertools.islice(csv.reader(f, delimiter=sep), 201)]
n = max(map(len, rows), default=0)
rows = [r + [""] * (n - len(r)) for r in rows]
size = [min(32, max(wide(r[i]) for r in rows)) for i in range(n)]
def cell(s, w):
    if wide(s) > w:
        while wide(s) > w - 1: s = s[:-1]
        s += "…"
    return s + " " * (w - wide(s))
colors = (34, 32, 33, 35, 36, 39)
for k, r in enumerate(rows):
    print("  ".join("\033[%s%dm%s\033[0m" % ("1;" if k == 0 else "", colors[i % 6], cell(c, size[i])) for i, c in enumerate(r)))
    if k == 0: print("\033[90m" + "─" * min(width, sum(size) + 2 * (n - 1)) + "\033[0m")
' "$file" "$w" || bat -p --color=always "$file" ;;

  sqlite)
    if has sqlite3 && [ "$(head -c 15 "$file")" = 'SQLite format 3' ]; then
      sqlite3 -readonly "$file" "select name from sqlite_master where type='table' and name not like 'sqlite_%' order by name" |
        while IFS= read -r name; do
          q=$(printf %s "$name" | sed 's/"/""/g')
          bold "$name  ($(sqlite3 -readonly "$file" "select count(*) from \"$q\""))"
        done
      echo
      sqlite3 -readonly "$file" .schema | bat -p --color=always -l sql
    else
      info
    fi ;;

  audio)
    ffprobe -v error -of default=nw=1 -sexagesimal -show_entries \
      stream=codec_name,sample_rate,channels:format=duration,bit_rate:format_tags "$file" |
      awk -F= '
        { k = tolower($1); sub(/^tag:/, "", k); sub(/^[^=]*=/, ""); if ($0 != "" && $0 != "N/A" && !(k in v)) { v[k] = $0; order[++n] = k } }
        function show(k) { if (k in v) { printf "\033[34m%-12s\033[0m %s\n", k, v[k]; delete v[k] } }
        END {
          sub(/\.[0-9]+$/, "", v["duration"]); if (v["bit_rate"]) v["bit_rate"] = int(v["bit_rate"] / 1000) " kbit/s"
          m = split("title artist album date track genre duration codec_name bit_rate sample_rate channels", first, " ")
          for (i = 1; i <= m; i++) if (v[first[i]] != "") show(first[i])
          for (i = 1; i <= n; i++) if (order[i] !~ /^(encoder|major_brand|minor_version|compatible_brands)$/) show(order[i])
        }' ;;

  plist)  # binary or XML; plutil is macOS only
    if has plutil; then plutil -convert xml1 -o - -- "$file" | bat -p --color=always -l xml
    else python3 -I -c 'import plistlib, pprint, sys; pprint.pprint(plistlib.load(open(sys.argv[1], "rb")))' "$file" | bat -p --color=always -l py; fi ;;

  cert)
    openssl x509 -in "$file" -noout -subject -issuer -dates || info
    openssl x509 -in "$file" -noout -text | grep -o 'DNS:.*' ;;

  *)    info ;;
esac
