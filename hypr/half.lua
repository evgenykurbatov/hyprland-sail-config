-- ~/.config/hypr/half.lua: half-screen workspaces, loaded from local.lua.
-- Super + H switches the current workspace between the normal layout (dwindle) and "master":
-- the first window or tab group keeps the left half even when it is alone, and further
-- windows share the right half. Other workspaces are not affected.
-- The choice lasts until Hyprland restarts or its config reloads.

hl.config({
    master = {
        mfact                = 0.5,       -- width of the left part
        always_keep_position = true,      -- keep that width when nothing is on the right
        orientation          = "left",
        new_status           = "slave",   -- new windows go to the right (upstream: "master")
    },
})

hl.bind("SUPER + H", function()
    local ws = hl.get_active_workspace()
    if not ws then return end
    local half = ws.tiled_layout ~= "master"
    hl.workspace_rule({
        workspace = (ws.id and ws.id > 0) and tostring(ws.id) or ws.addressable_name,
        layout    = half and "master" or "dwindle",
    })
    local msg = half and "Half-screen layout" or "Normal layout"
    hl.exec_cmd("swayosd-client --custom-message '" .. msg .. "' --custom-icon view-dual-symbolic"
        .. " || notify-send '" .. msg .. "'")
end, { description = "Half-screen / normal layout" })
