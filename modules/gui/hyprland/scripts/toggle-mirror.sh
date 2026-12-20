#!/usr/bin/env bash
# Toggle mirroring the laptop screen onto the first external monitor.
# `hyprctl keyword` doesn't work with a Lua config, so this uses `hyprctl eval`.

MAIN="eDP-1"

mapfile -t externals < <(hyprctl monitors all -j | jq -r --arg main "$MAIN" \
  '.[] | select(.name != $main) | .name')

if [ "${#externals[@]}" -eq 0 ]; then
  notify-send "No external monitor connected"
  exit 1
fi

PROJECTOR="${externals[0]}"

current=$(hyprctl monitors all -j | jq -r --arg p "$PROJECTOR" \
  '.[] | select(.name==$p) | .mirrorOf')

if [ "$current" = "none" ] || [ -z "$current" ]; then
  hyprctl eval "hl.monitor({ output = \"$PROJECTOR\", mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"$MAIN\" })"
  notify-send "Mirroring on" "$MAIN -> $PROJECTOR"
else
  hyprctl eval "hl.monitor({ output = \"$PROJECTOR\", mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"\" })"
  notify-send "Mirroring off" "$PROJECTOR extended"
fi
