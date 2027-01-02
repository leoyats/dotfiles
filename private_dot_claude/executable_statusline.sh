#!/bin/sh
# Claude Code status line: Starship draws the project ([profiles] in starship.toml), this adds the agent pill:
# model, context, and the plan limits with the time they reset.
#   blue-grey = fine; yellow = a limit is at 60% or the context at 80%; red = a limit is at 80%; bold = the reason
# Claude Code sends the limits only after the first reply, and not on every plan. They are common for all sessions,
# so the last reading is kept in a file until its window resets.
input=$(cat)
project=$(printf '%s' "$input" | starship statusline claude-code)
cache=${XDG_CACHE_HOME:-$HOME/.cache}/claude-limits.json
old=$(cat "$cache" 2>/dev/null)

out=$(printf '%s' "$input" | jq -r --arg project "$project" --arg old "$old" --argjson width "${COLUMNS:-0}" '
  def num: if type == "number" then . else null end;
  def time: (if . - now < 86400 then "%H:%M" else "%a" end) as $f | localtime | strftime($f);
  def part($icon; $level): {text: "\($icon) \(.)", bold: ($level > 0), level: $level};
  def window($icon): select(. != null)
    | (.used_percentage | round) as $p | (if $p >= 80 then 2 elif $p >= 60 then 1 else 0 end) as $l
    | {percent: ("\($p)%" | part($icon; $l)), reset: " → \(.resets_at | time)"};
  def draw: map((if .bold then "\u001b[1m" else "" end) + .text + (if .bold then "\u001b[22m" else "" end)) | join("  ");
  def width: gsub("\u001b\\[[0-9;]*m"; "") | length;

  ($project | gsub("^\n+|\n+$"; "")) as $project
  | ((($old | fromjson?) // {}) + ((.rate_limits // {}) | {five_hour, seven_day} | with_entries(select(.value != null)))
      | with_entries(select((.value.used_percentage | num) and (.value.resets_at | num) and .value.resets_at > now))) as $limits
  | ((.model.display_name // "Claude")
      + (.effort.level // "" | if . == "" or . == "medium" then "" else " " + . end) | part("󰚩"; 0)) as $model
  | [.context_window.used_percentage | num | select(. != null) | round
      | . as $p | "\($p)%" | part("󰧑"; if $p >= 80 then 1 else 0 end)] as $context
  | [$limits.five_hour | window("󰅐")] as $five
  | [$limits.seven_day | window("󰨳") | select(.percent.level > 0)] as $week
  | ([$context[], ($five + $week)[].percent | .level] | max // 0) as $level
  | (["37;47", "33;43", "31;41"][$level] | split(";")) as [$fg, $bg]
  # Narrow window: first without the reset times, then only the limits that matter, then none
  | [ [$model] + $context + [($five + $week)[] | .percent + {text: (.percent.text + .reset)}],
      [$model] + $context + [($five + $week)[].percent],
      [$model] + $context + [($five + $week)[].percent | select(.level > 0)],
      [$model] + $context ]
  | map("\($project) \u001b[\($fg)m\ue0b6\u001b[30;\($bg)m" + draw + "\u001b[0m\u001b[\($fg)m\ue0b4\u001b[0m") as $lines
  | ($limits | tojson), (first($lines[] | select($width == 0 or width <= $width - 4)) // $lines[-1])
' 2>/dev/null)

if [ -z "$out" ]; then   # no jq, or input it can not read
  printf '%s\n' "$project"
  exit 0
fi
new=${out%%
*}
if [ "$new" != "$old" ] && mkdir -p "${cache%/*}"; then
  printf '%s\n' "$new" > "$cache.$$" && mv -f "$cache.$$" "$cache"
fi
printf '%s\n' "${out#*
}"
