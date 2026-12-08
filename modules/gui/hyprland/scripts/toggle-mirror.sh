#!/usr/bin/env bash
# Toggle the default mic's mute state and sync the mic-mute LED with it.

wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle

# grep -c exits 1 on zero matches, which would abort under pipefail
muted=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -c MUTED || true)
brightnessctl -d platform::micmute set "$muted" > /dev/null
