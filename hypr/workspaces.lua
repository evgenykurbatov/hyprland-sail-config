-- ~/.config/hypr/workspaces.lua: fixed, named workspaces, loaded from local.lua.
-- Each entry is { number, name }. They exist from login (even when empty), keep their
-- name across restarts, and are reached with Super + <number> or Super + W <name>.
-- Edit the list and save: Hyprland reloads on its own (or run `hyprctl reload`).
-- Workspaces made later with Super + W are temporary and take the next free number.

local workspaces = {
    { 1, "web" },
    { 2, "tg"  },
    { 3, "obs" },
}

for _, ws in ipairs(workspaces) do
    hl.workspace_rule({
        workspace    = tostring(ws[1]),
        default_name = ws[2],
        persistent   = true,
    })
end
