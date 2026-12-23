-- ~/.config/hypr/layouts.lua: keyboard layout (us / ru) per window, loaded from local.lua.
-- Hyprland keeps one layout for the whole keyboard. This remembers it for the window that loses
-- focus and restores it for the one that gets focus. Super + Space changes the focused window only.
-- New windows start in NEW_WINDOW. Menus (fuzzel, rofi) and hyprlock are not windows: they use
-- the layout that is active when they open. A config reload forgets the remembered layouts;
-- open windows then keep the layout that is active when they next get focus.

local NEW_WINDOW = 0      -- position in kb_layout (local.lua), from 0: us = 0, ru = 1

local saved   = {}        -- window id -> layout
local focused = nil       -- id of the focused window
local pending = nil       -- layout being switched to; hyprctl needs a moment to apply it
local attempt = 0

local function keyboard_layout()
    for _, d in ipairs(hl.get_devices()) do
        if d.type == "keyboard" and d.main then return d.active_layout_index end
    end
end

local function apply(layout)
    hl.exec_cmd("hyprctl switchxkblayout all " .. layout)
end

local function switch(layout)
    if (pending or keyboard_layout()) == layout then return end
    pending = layout
    attempt = attempt + 1
    local this = attempt
    apply(layout)
    -- Quick focus changes start several hyprctl's, which may finish out of order: check the result
    hl.timer(function()
        if this ~= attempt then return end
        if keyboard_layout() ~= layout then apply(layout) end
        pending = nil
    end, { timeout = 200, type = "oneshot" })
end

local function on_focus(window)
    local id = window and window.stable_id
    if id == focused then return end
    if focused then saved[focused] = pending or keyboard_layout() end
    focused = id
    if id and saved[id] then switch(saved[id]) end
end

hl.on("window.active", on_focus)

hl.on("window.open", function(window)
    if not window then return end
    saved[window.stable_id] = NEW_WINDOW
    if window.stable_id == focused then switch(NEW_WINDOW) end   -- focused before this event
end)

hl.on("window.destroy", function(window)
    if window then saved[window.stable_id] = nil end
end)

-- After a reload a window is already focused
local active = hl.get_active_window()
focused = active and active.stable_id
