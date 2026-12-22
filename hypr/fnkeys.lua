-- ~/.config/hypr/fnkeys.lua: ThinkPad T14s Fn row, loaded from local.lua.
-- F1–F6 and the media keys are bound in hyprland.lua (upstream); when swayosd is installed they
-- are rebound here to the same actions plus an on-screen bar. F7–F9 are bound here.
-- Fn + Esc toggles Fn Lock: with the Esc light on, these work without holding Fn.
-- Needs: swayosd (OSD, started from local.lua), rfkill (F8), nwg-displays (F7). See ../packages.txt.

local scripts = os.getenv("HOME") .. "/.config/hypr/scripts/"

local function has(path)
    local f = io.open(path, "r")
    if f then f:close() return true end
    return false
end

if has("/usr/bin/swayosd-client") then
    local osd = "swayosd-client "
    local keys = {
        -- key                     swayosd arguments                          description             repeat
        { "XF86AudioMute",         "--output-volume mute-toggle",             "Mute speakers",        false },
        { "XF86AudioLowerVolume",  "--output-volume -5",                      "Volume down",          true  },
        { "XF86AudioRaiseVolume",  "--output-volume +5 --max-volume 100",     "Volume up",            true  },
        { "XF86AudioMicMute",      "--input-volume mute-toggle",              "Microphone on / off",  false },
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
end

-- F7: display layout (arrange / mirror monitors)
hl.bind("XF86Display", hl.dsp.exec_cmd("nwg-displays"), { description = "Display settings" })

-- F8: airplane mode, all radios off / on
hl.bind("XF86RFKill", hl.dsp.exec_cmd(scripts .. "airplane.sh"), { locked = true, description = "Airplane mode on / off" })

-- F9: notification panel (same as Super + N)
hl.bind("XF86NotificationCenter", hl.dsp.exec_cmd("swaync-client -t -sw"), { description = "Notification panel" })

-- F10 / F11 (XF86PickupPhone / XF86HangupPhone) and F12 (XF86Favorites) are left free.
