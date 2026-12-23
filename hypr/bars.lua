-- ~/.config/hypr/bars.lua: window title bars (hyprbars plugin), loaded from local.lua.
-- Needs: sudo apt install hyprland-plugin-hyprbars (listed in ../packages.txt)
-- Without the plugin, Super + B only shows a notification saying it is missing.

local pluginPath = "/usr/lib/x86_64-linux-gnu/hyprland/plugins/libhyprbars.so"

local f = io.open(pluginPath, "r")
if not f then
    -- Plugin missing: Super + B says why nothing happens
    return { toggle = function()
        hl.exec_cmd("notify-send 'Title bars' 'hyprbars is not installed: sudo apt install hyprland-plugin-hyprbars'")
    end }
end
f:close()

local ok, err = pcall(hl.plugin.load, pluginPath)
if not ok or not hl.plugin.hyprbars then
    hl.notification.create({ text = "hyprbars failed to load: " .. tostring(err), timeout = 8000 })
    return { toggle = function()
        hl.exec_cmd("notify-send 'Title bars' 'hyprbars failed to load'")
    end }
end

hl.config({
    plugin = {
        hyprbars = {
            enabled           = false,   -- off at start; Super + B turns them on
            bar_height        = 22,
            bar_color         = "rgba(1e1e1eee)",
            ["col.text"]      = "rgb(dddddd)",
            bar_text_font     = "Adwaita Sans",
            bar_text_size     = 10,
            bar_text_align    = "center",
            bar_part_of_window = true,
            bar_precedence_over_border = true,
            bar_padding       = 8,
            bar_button_padding = 6,
            -- double-click the bar: maximize / restore
            on_double_click   = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
        },
    },
})

-- Buttons are listed right-to-left: the first one is the rightmost.
hl.plugin.hyprbars.add_button({   -- close
    bg_color = "rgb(e0443e)", fg_color = "rgb(ffffff)", size = 14, icon = "×",
    action   = "hyprctl dispatch 'hl.dsp.window.close()'",
})
hl.plugin.hyprbars.add_button({   -- maximize / restore
    bg_color = "rgb(e8b130)", fg_color = "rgb(000000)", size = 14, icon = "□",
    action   = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
})
hl.plugin.hyprbars.add_button({   -- float / tile
    bg_color = "rgb(3eb04e)", fg_color = "rgb(000000)", size = 14, icon = "◇",
    action   = [[hyprctl dispatch 'hl.dsp.window.float({ action = "toggle" })']],
})

-- Super + B: show / hide the title bars (hidden at start)
local barsOn = false
local function toggle()
    barsOn = not barsOn
    hl.config({ plugin = { hyprbars = { enabled = barsOn } } })
end

return { toggle = toggle }   -- bound in keybindings.lua
