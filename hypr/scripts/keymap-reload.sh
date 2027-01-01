#!/bin/sh
# Apply an edited ~/.config/hypr/keymap.xkb to the running desktop.
# "hyprctl reload" alone doesn't: Hyprland rebuilds the keyboard map only when the kb_file
# setting itself changes, so point it somewhere else for a moment first.
set -eu
"$(dirname "$(readlink -f "$0")")/keymap-check.py" >/dev/null     # don't load a broken file
hyprctl -q eval 'hl.config({ input = { kb_file = "/nonexistent.xkb" } })'
sleep 0.3
hyprctl -q reload
