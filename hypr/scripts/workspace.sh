#!/bin/sh
# Ion3-style named workspaces for Hyprland, with fuzzel as the prompt.
#   workspace.sh go      type part of a name: jump to it, or create it if nothing matches
#   workspace.sh move    same, but send the focused window there
#   workspace.sh rename  give the current workspace a new name
# The list matches on workspace names and window titles. Enter on a highlighted row picks it;
# to create a new name that also matches something, press Shift+Enter (fuzzel's "use typed text").
set -eu

mode=${1:-go}

menu() {  # menu <prompt> <placeholder>
    fuzzel --dmenu --prompt="$1 " --placeholder="$2" --lines=15 --width=60
}

# Lua string literal for a value (JSON string escaping is valid Lua here)
lua_str() { printf '%s' "$1" | jq -Rs .; }

# Workspace selector: plain numbers stay numeric workspaces, anything else is "name:..."
selector() {
    case $1 in
        ''|*[!0-9]*) lua_str "name:$1" ;;
        *)           printf '%s' "$1" ;;
    esac
}

# One row per workspace: "<name>\t<windows> · <last window title>", current one marked
list() {
    cur=$(hyprctl activeworkspace -j | jq -r .name)
    hyprctl workspaces -j | jq -r --arg cur "$cur" '
        map(select(.name | startswith("special:") | not))
        | sort_by(if (.name | test("^[0-9]+$")) then [0, (.name | tonumber), ""] else [1, 0, .name] end)
        | .[]
        | "\(.name)\t\(if .name == $cur then "● " else "" end)\(.windows) win · \(.lastwindowtitle)"'
}

pick() {  # pick <prompt> <placeholder> -> workspace name (typed or chosen)
    sel=$(list | menu "$1" "$2") || exit 0
    name=$(printf '%s' "$sel" | cut -f1 | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
    [ -n "$name" ] || exit 0
    printf '%s' "$name"
}

case $mode in
    go)
        name=$(pick "Workspace:" "type to find, or a new name to create")
        hyprctl dispatch "hl.dsp.focus({ workspace = $(selector "$name") })" >/dev/null
        ;;
    move)
        name=$(pick "Move window to:" "type to find, or a new name to create")
        hyprctl dispatch "hl.dsp.window.move({ workspace = $(selector "$name") })" >/dev/null
        ;;
    rename)
        cur=$(hyprctl activeworkspace -j | jq -r .name)
        new=$(printf '' | menu "Rename '$cur' to:" "new name") || exit 0
        new=$(printf '%s' "$new" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
        [ -n "$new" ] || exit 0
        hyprctl dispatch "hl.dsp.workspace.rename({ workspace = hl.get_active_workspace().addressable_name, name = $(lua_str "$new") })" >/dev/null
        ;;
    *)
        echo "usage: $0 go|move|rename" >&2; exit 2 ;;
esac
