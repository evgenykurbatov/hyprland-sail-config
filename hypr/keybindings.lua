-- ~/.config/hypr/keybindings.lua: all personal keybindings, loaded last from local.lua.
-- The basic ones (Super + Q/E/C/V/P/J/S, arrows, 1…0, mouse) are in hyprland.lua (upstream example).
-- When you change something here, update keybindings.txt too: it is the list shown by Super + ?.
-- A key bound twice fires both bindings: hl.unbind() an upstream one before binding it again.

local mainMod = "SUPER"
local scripts = os.getenv("HOME") .. "/.config/hypr/scripts/"

local function has(path)
    local f = io.open(path, "r")
    if f then f:close() return true end
    return false
end

---------------- Apps ----------------

-- Super + R: fuzzel app menu; replaces the plain fuzzel bind from hyprland.lua
hl.unbind(mainMod .. " + R")
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(scripts .. "fuzzel-apps.sh"), { description = "App menu (fuzzel)" })

-- Super + D: rofi app menu as an icon grid (~/.config/rofi/config.rasi).
-- The app list comes from scripts/rofi-apps.py: Shift + Enter / Shift + click start the app floating.
-- Without rofi installed it only shows a notification saying so.
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(
    [[if command -v rofi >/dev/null; then ]] ..
    [[rofi -modi "apps:$HOME/.config/hypr/scripts/rofi-apps.py,window,run" -show apps; ]] ..
    [[else notify-send 'App grid' 'rofi is not installed: sudo apt install rofi'; fi]]
), { description = "App grid (rofi)" })

-- Notification panel; history of older notifications (also dismissed ones) and of everything copied
hl.bind(mainMod .. " + N",         hl.dsp.exec_cmd("swaync-client -t -sw"),             { description = "Notification panel" })
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd(scripts .. "notifications.py show"), { description = "Notification history" })
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd(scripts .. "clipboard.sh menu"),     { description = "Clipboard history" })

hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"), { description = "Lock screen" })

-- Super + ? (Shift + /): popup with the list from keybindings.txt
hl.bind(mainMod .. " + SHIFT + slash", hl.dsp.exec_cmd(scripts .. "keybindings.py"), { description = "Show keybinding list" })

---------------- Windows ----------------

hl.bind("ALT + Tab",         hl.dsp.window.cycle_next(),                 { description = "Next window" })
hl.bind("ALT + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }), { description = "Previous window" })

hl.bind(mainMod .. " + B", require("bars").toggle, { description = "Toggle title bars" })
hl.bind(mainMod .. " + H", require("half").toggle, { description = "Half-screen / normal layout" })

-- Click to focus (default, see local.lua) or focus follows mouse; the pointer then also
-- jumps to the window that the keyboard focuses
local focusFollowsMouse = false
hl.bind(mainMod .. " + SHIFT + F", function()
    focusFollowsMouse = not focusFollowsMouse
    hl.config({
        input  = { follow_mouse = focusFollowsMouse and 1 or 2 },
        cursor = { no_warps = not focusFollowsMouse },
    })
    local msg = focusFollowsMouse and "Focus follows mouse" or "Click to focus"
    hl.exec_cmd("swayosd-client --custom-message '" .. msg .. "' --custom-icon input-mouse-symbolic"
        .. " || notify-send '" .. msg .. "'")
end, { description = "Toggle focus follows mouse" })

---------------- Tabs (window groups, see tabs.lua) ----------------

-- Turn the focused window into a tab group, or dissolve its group
hl.bind(mainMod .. " + T", hl.dsp.group.toggle(), { description = "Make / dissolve tab group" })

-- Add the focused window as a tab to the neighbour in that direction
-- (creates the group if the neighbour isn't in one yet)
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mainMod .. " + CTRL + " .. dir, hl.dsp.window.move({ into_or_create_group = dir }),
        { description = "Tab onto window " .. dir })
end

-- Take the focused tab out of its group into its own tile
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.window.move({ out_of_group = true }), { description = "Pull tab out of group" })

hl.bind(mainMod .. " + Tab",         hl.dsp.group.next(), { description = "Next tab" })
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.group.prev(), { description = "Previous tab" })

-- Lock the group: no windows join or leave it until unlocked
hl.bind(mainMod .. " + CTRL + T", hl.dsp.group.lock({ action = "toggle" }), { description = "Lock / unlock tab group" })

---------------- Workspaces ----------------

-- Ion3-style named workspaces (scripts/workspace.sh): type part of a name to jump,
-- or a new name to create one. Shift+Enter uses the typed text even if something matches.
hl.bind(mainMod .. " + W",         hl.dsp.exec_cmd(scripts .. "workspace.sh go"),     { description = "Go to / create named workspace" })
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(scripts .. "workspace.sh move"),   { description = "Move window to named workspace" })
hl.bind(mainMod .. " + CTRL + W",  hl.dsp.exec_cmd(scripts .. "workspace.sh rename"), { description = "Rename current workspace" })

---------------- Screenshots (grim + slurp) ----------------

hl.bind("Print",         hl.dsp.exec_cmd([[grim -g "$(slurp)" - | wl-copy]]), { description = "Screenshot area to clipboard" })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd([[grim ~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png]]), { description = "Full screenshot to file" })

---------------- ThinkPad T14s Fn row ----------------
-- F1–F6 and the media keys are bound in hyprland.lua (upstream); when swayosd is installed they
-- are rebound here to the same actions plus an on-screen bar. F7–F9 are bound here.
-- Fn + Esc toggles Fn Lock: with the Esc light on, these work without holding Fn.
-- Needs: swayosd (OSD, started from local.lua), rfkill (F8), nwg-displays (F7). See ../packages.txt.

if has("/usr/bin/swayosd-client") then
    local osd = "swayosd-client "
    local keys = {
        -- key                     swayosd arguments                          description             repeat
        { "XF86AudioMute",         "--output-volume mute-toggle",             "Mute speakers",        false },
        { "XF86AudioLowerVolume",  "--output-volume -5",                      "Volume down",          true  },
        { "XF86AudioRaiseVolume",  "--output-volume +5 --max-volume 100",     "Volume up",            true  },
        { "XF86MonBrightnessDown", "--brightness -5",                         "Brightness down",      true  },
        { "XF86MonBrightnessUp",   "--brightness +5",                         "Brightness up",        true  },
        { "XF86AudioPlay",         "--playerctl play-pause",                  "Play / pause",         false },
        { "XF86AudioPause",        "--playerctl play-pause",                  "Play / pause",         false },
        { "XF86AudioNext",         "--playerctl next",                        "Next track",           false },
        { "XF86AudioPrev",         "--playerctl prev",                        "Previous track",       false },
    }
    for _, k in ipairs(keys) do
        hl.unbind(k[1])   -- drop the upstream bind, or both would fire
        hl.bind(k[1], hl.dsp.exec_cmd(osd .. k[2]),
            { locked = true, repeating = k[4], description = k[3] })
    end

    -- F4: swayosd 0.3.0 changes the microphone volume but its "--input-volume mute-toggle" does
    -- nothing, so mic-mute.sh mutes every microphone with wpctl and swayosd only shows the result.
    hl.unbind("XF86AudioMicMute")
    hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/mic-mute.sh"),
        { locked = true, description = "Microphone on / off" })
end

-- F7: display layout (arrange / mirror monitors)
hl.bind("XF86Display", hl.dsp.exec_cmd("nwg-displays"), { description = "Display settings" })

-- F8: airplane mode, all radios off / on
hl.bind("XF86RFKill", hl.dsp.exec_cmd(scripts .. "airplane.sh"), { locked = true, description = "Airplane mode on / off" })

-- F9: notification panel (same as Super + N)
hl.bind("XF86NotificationCenter", hl.dsp.exec_cmd("swaync-client -t -sw"), { description = "Notification panel" })

-- F10 / F11 (XF86PickupPhone / XF86HangupPhone) and F12 (XF86Favorites) are left free.

---------------- Chained keybindings (example, commented out) ----------------
-- Like Emacs prefixes: Super + X, then more keys, without holding Super. Each level is a
-- "submap", a separate set of keys, and a key can open another one, so chains can be any length.
--   Super + X, N       notification panel
--   Super + X, W, F    float / tile the window
--   Super + X, W, C    close the window
-- Rules: * Esc cancels the chain. Bind it at EVERY level: until a submap is left, the normal
--          keybindings don't work.
--        * "reset" as the second argument of define_submap leaves the submap after one command;
--          keys that open a deeper level still work.
--        * A key that isn't in the submap goes to the focused window; the chain stays open.
-- To use it: delete the "--[[" and "--]]" lines and list the keys in keybindings.txt.

--[[
local function cancelKey()
    hl.bind("escape", hl.dsp.submap("reset"), { description = "Cancel" })
end

hl.bind(mainMod .. " + X", hl.dsp.submap("x"), { description = "Prefix: more commands" })

hl.define_submap("x", "reset", function()
    hl.bind("N", hl.dsp.exec_cmd("swaync-client -t -sw"), { description = "Notification panel" })
    hl.bind("W", hl.dsp.submap("x w"), { description = "Prefix: window" })
    cancelKey()
end)

hl.define_submap("x w", "reset", function()
    hl.bind("F", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
    hl.bind("C", hl.dsp.window.close(), { description = "Close window" })
    cancelKey()
end)
--]]
