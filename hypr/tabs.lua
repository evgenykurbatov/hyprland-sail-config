-- ~/.config/hypr/tabs.lua: tabbed windows (Hyprland "groups"), loaded from local.lua.
-- A group is one tile in the layout holding several windows; one is shown at a time,
-- with a tab bar on top. New windows opened from a focused group join it as new tabs.

local mainMod = "SUPER"

hl.config({
    group = {
        auto_group         = true,   -- a window opened while a group is focused becomes a new tab
        insert_after_current = true, -- new tab goes right after the current one
        drag_into_group    = 1,      -- drag a window onto a tab bar to add it
        merge_groups_on_drag = true,
        focus_removed_window = true,

        col = {
            border_active   = "rgba(33ccffee)",
            border_inactive = "rgba(595959aa)",
            border_locked_active   = "rgba(e8b130ee)",
            border_locked_inactive = "rgba(8a6a20aa)",
        },

        groupbar = {
            enabled          = true,
            render_titles    = true,
            font_family      = "Adwaita Sans",
            font_size        = 10,
            height           = 18,
            -- filled tabs
            gradients        = true,
            gradient_rounding = 1,
            indicator_height = 0,
            gaps_in          = 2,
            gaps_out         = 2,
            keep_upper_gap   = false,
            middle_click_close = false,   -- middle-click a tab to close that window
            scrolling        = true,     -- mouse wheel over the tab bar switches tabs

            col = {
                active          = "rgba(33ccffdd)",
                inactive        = "rgba(3a3a3add)",
                locked_active   = "rgba(e8b130dd)",
                locked_inactive = "rgba(5a4a20dd)",
            },
            text_color          = "rgb(1e1e1e)",
            text_color_inactive = "rgb(cccccc)",
        },
    },
})

-- Super + T: turn the focused window into a tab group (or dissolve its group)
hl.bind(mainMod .. " + T", hl.dsp.group.toggle(), { description = "Make / dissolve tab group" })

-- Super + Ctrl + Arrow: add the focused window as a tab to the neighbour in that direction
-- (creates the group if the neighbour isn't in one yet)
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mainMod .. " + CTRL + " .. dir, hl.dsp.window.move({ into_or_create_group = dir }),
        { description = "Tab onto window " .. dir })
end

-- Super + Shift + T: take the focused tab out of its group into its own tile
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.window.move({ out_of_group = true }), { description = "Pull tab out of group" })

-- Super + Tab / Super + Shift + Tab: next / previous tab
hl.bind(mainMod .. " + Tab",         hl.dsp.group.next(), { description = "Next tab" })
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.group.prev(), { description = "Previous tab" })

-- Super + Ctrl + T: lock the group (no windows join or leave it until unlocked)
hl.bind(mainMod .. " + CTRL + T", hl.dsp.group.lock_active({ action = "toggle" }), { description = "Lock / unlock tab group" })
