#!/bin/sh
# Clipboard history (text and images), kept by cliphist and shown in fuzzel.
#   clipboard.sh watch   record everything copied; started at login from local.lua
#   clipboard.sh menu    pick an old item (Super + Shift + V): Enter copies it again,
#                        Alt + Delete removes it from the history
#   clipboard.sh bar     Waybar icon: its tooltip shows the newest items
#   clipboard.sh store   used by "watch" for each copy
# Passwords from KeePassXC and other apps that mark them as secret are not recorded.
# The history is in ~/.cache/cliphist, readable only by you. `cliphist wipe` empties it.
set -eu
umask 077

if ! command -v cliphist >/dev/null; then
    [ "${1:-}" = menu ] && notify-send 'Clipboard history' 'cliphist is not installed: sudo apt install cliphist'
    exit 1
fi

case ${1:-} in
    watch)
        exec 9>"$XDG_RUNTIME_DIR/clipboard-watch.lock"
        flock -n 9 || exit 0   # already running
        # Separate watchers: an image copied in a browser also offers its HTML code
        wl-paste --type text --watch "$0" store &
        exec wl-paste --type image --watch "$0" store
        ;;
    store)
        # Only real data: "sensitive" is a password, and on "clear" (KeePassXC empties the
        # clipboard after a while) cliphist would delete the newest item, whatever it is
        [ "${CLIPBOARD_STATE:-}" = data ] || exit 0
        cliphist store
        pkill -RTMIN+8 -x waybar || true   # refresh the icon's tooltip
        ;;
    bar)
        # One JSON line; @html because Waybar reads tooltips as markup
        { cliphist list 2>/dev/null || true; } | head -n 8 | jq -Rsc '
            split("\n") | map(select(. != "") | sub("^[0-9]+\t"; "")
                | if length > 60 then .[:60] + "…" else . end | @html)
            | {text: "clipboard",
               tooltip: (if length == 0 then "Clipboard history is empty" else join("\n") end)}'
        ;;
    menu)
        "$0" watch >/dev/null 2>&1 &   # in case it isn't running yet (just installed)
        code=0
        item=$(cliphist list | fuzzel --dmenu --prompt='Clipboard: ' --no-sort --with-nth=2 \
            --placeholder='Enter: copy, Alt+Delete: remove' --width=100) || code=$?
        [ -n "$item" ] || exit 0
        case $code in
            0)  printf '%s\n' "$item" | cliphist decode | wl-copy ;;
            10) printf '%s\n' "$item" | cliphist delete; pkill -RTMIN+8 -x waybar || true; exec "$0" menu ;;   # custom-1 in fuzzel.ini
        esac
        ;;
    *)
        echo "usage: $0 watch|menu|bar" >&2; exit 2 ;;
esac
