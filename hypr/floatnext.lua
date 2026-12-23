-- ~/.config/hypr/floatnext.lua: "start floating" for the app menus, loaded from local.lua.
-- Shift + Enter in fuzzel (scripts/fuzzel-apps.sh) and rofi (scripts/rofi-apps.py) calls
-- float_next() through `hyprctl eval`; the next window to open then floats, centered.
-- Rules given to exec_cmd aren't enough: they follow the started process, and apps that are
-- already running (GNOME Console, Obsidian, Nautilus, …) open the window from the old one.

local WAIT = 20   -- seconds to wait for the window

local rule = hl.window_rule({
    name    = "float-next",
    match   = { class = ".*" },
    float   = true,
    center  = true,
    group   = "barred",   -- don't become a tab of the focused group
    enabled = false,
})

local calls = 0

function float_next()   -- global, so that hyprctl eval can call it
    calls = calls + 1
    local this = calls
    rule:set_enabled(true)
    hl.timer(function()
        if this == calls then rule:set_enabled(false) end
    end, { timeout = WAIT * 1000, type = "oneshot" })
end

hl.on("window.open", function() rule:set_enabled(false) end)
