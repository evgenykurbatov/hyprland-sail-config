#!/bin/sh
# Ion3-style named workspaces for Hyprland, with fuzzel as the prompt.
#   workspace.sh go      type part of a name: jump to it, or create it if nothing matches
#   workspace.sh move    same, but send the focused window there
#   workspace.sh rename  give the current workspace a new name
# The list matches on workspace names and window titles. Enter on a highlighted row picks it;
# to create a new name that also matches something, press Shift+Enter (fuzzel's "use typed text").
#
# Every workspace keeps a number, so Super + 1…0 reach named ones too: an existing name is
# addressed by its number (Hyprland's "name:" lookup misses renamed numbered workspaces and
# would create a duplicate), and a new name takes the first free number, then gets renamed.
set -eu

mode=${1:-go}

menu() {  # menu <prompt> <placeholder>
    fuzzel --dmenu --prompt="$1 " --placeholder="$2" --lines=15 --width=60
}

# Lua string literal for a value (JSON string escaping is valid Lua here)
lua_str() { printf '%s' "$1" | jq -Rs .; }

# Selector for an existing workspace called $1: its number, or "name:..." for one created by
# name before this script numbered everything (those have no positive number). Empty if none.
existing() {
    hyprctl workspaces -j | jq -r --arg n "$1" '
        map(select(.name == $n))
        | sort_by(if (.id | type) == "number" and .id > 0 then 0 else 1 end)   # numbered first
        | first
        | if . == null then ""
          elif (.id | type) == "number" and .id > 0 then (.id | tostring)
          else ("name:" + .name | tojson) end'
}

# Lowest positive workspace number not in use
free_number() {
    hyprctl workspaces -j | jq '[.[].id | select(type == "number" and . > 0)] as $used
        | first(range(1; 1000) | select(. as $i | $used | index($i) | not))'
}

# Resolve a typed or picked name to a selector; a new name gets a free number, which the
# caller's dispatch creates and finish then renames.
target() {
    case $1 in
        *[!0-9]*) ;;
        *) printf '%s' "$1"; return ;;   # plain number: numbered workspace
    esac
    sel=$(existing "$1")
    if [ -n "$sel" ]; then printf '%s' "$sel"; return; fi
    printf '%s' "$(free_number)"
}

finish() {  # finish <name> <selector>: give a newly created numbered workspace its name
    case $1 in *[!0-9]*) ;; *) return ;; esac
    [ "$1" = "$(hyprctl workspaces -j | jq -r --argjson id "$2" 'map(select(.id == $id)) | first | .name // ""' 2>/dev/null)" ] && return
    hyprctl dispatch "hl.dsp.workspace.rename({ workspace = $2, name = $(lua_str "$1") })" >/dev/null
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
        sel=$(target "$name")
        hyprctl dispatch "hl.dsp.focus({ workspace = $sel })" >/dev/null
        case $sel in [0-9]*) finish "$name" "$sel" ;; esac
        ;;
    move)
        name=$(pick "Move window to:" "type to find, or a new name to create")
        sel=$(target "$name")
        hyprctl dispatch "hl.dsp.window.move({ workspace = $sel })" >/dev/null
        case $sel in [0-9]*) finish "$name" "$sel" ;; esac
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
