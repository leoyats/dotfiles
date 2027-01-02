#!/bin/sh
# Ctrl-B D in Herdr: reviewr can't follow the light/dark mode, so set its theme first, then open or close it
theme=tokyo-night-day
if [ "$(uname)" = Darwin ]; then
  [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" = Dark ] && theme=tokyo-night
else
  # KDE and GNOME both answer here: 1 = dark
  case "$(busctl --user call org.freedesktop.portal.Desktop /org/freedesktop/portal/desktop \
    org.freedesktop.portal.Settings ReadOne ss org.freedesktop.appearance color-scheme 2>/dev/null)" in
    *' 1') theme=tokyo-night ;;
  esac
fi

config=$HOME/.config/herdr/plugins/config/persiyanov.reviewr/config.toml
if [ -f "$config" ] && ! grep -qx "theme = \"$theme\"" "$config"; then
  new=$(sed "s/^theme = .*/theme = \"$theme\"/" "$config") && printf '%s\n' "$new" > "$config"
fi
exec "${HERDR_BIN_PATH:-herdr}" plugin action invoke toggle --plugin persiyanov.reviewr
