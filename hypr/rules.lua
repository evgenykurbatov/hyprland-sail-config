-- ~/.config/hypr/rules.lua: per-app window rules, loaded from local.lua.
-- Find an app's class with `hyprctl clients` (the "class:" line) while it is open.
-- Rule options: https://wiki.hypr.land/configuring/basics/window-rules/

-- Apps that always open floating and centered
local floating = {
    "org.gnome.Loupe",   -- Image Viewer
}

for _, class in ipairs(floating) do
    hl.window_rule({
        name   = "float-" .. class,
        match  = { class = "^(" .. class:gsub("%.", "\\.") .. ")$" },
        float  = true,
        center = true,
    })
end
