-- ~/.config/hypr/local.lua: loaded by `require("local")` at the end of hyprland.lua
-- (written by user-setup.sh, Migration.md §4.3). Edit freely; it is never overwritten.
-- Hyprland >= 0.55 uses Lua config; API reference: /usr/share/hypr/stubs/hl.meta.lua

-- Keyboard: US + RU, switch with Super+Space.
-- Click to focus by default (follow_mouse = 2: hovering a window only lets you scroll it),
-- and the pointer stays put when the keyboard moves focus (no_warps).
-- Super + Shift + F switches to focus-follows-mouse (pointer jumps to the focused window) and back.
-- Touchpad scrolls "naturally" (content moves with the fingers); TrackPoint and mice don't.
hl.config({
    input = {
        kb_layout    = "us,ru",
        kb_options   = "grp:win_space_toggle",
        follow_mouse = 2,
        touchpad     = { natural_scroll = true },
    },
    cursor = { no_warps = true },
})

local focusFollowsMouse = false
hl.bind("SUPER + SHIFT + F", function()
    focusFollowsMouse = not focusFollowsMouse
    hl.config({
        input  = { follow_mouse = focusFollowsMouse and 1 or 2 },
        cursor = { no_warps = not focusFollowsMouse },
    })
    local msg = focusFollowsMouse and "Focus follows mouse" or "Click to focus"
    hl.exec_cmd("swayosd-client --custom-message '" .. msg .. "' --custom-icon input-mouse-symbolic"
        .. " || notify-send '" .. msg .. "'")
end, { description = "Toggle focus follows mouse" })

-- UTF-8 locale for apps started from Hyprland (system default LANG=C breaks Cyrillic)
hl.env("LANG", "en_US.UTF-8")

-- Wayland hints for toolkits
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")

-- Session services that GNOME Shell would normally start
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets,ssh")
    hl.exec_cmd("swaync")
    hl.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/clipboard.sh watch")   -- clipboard history
    hl.exec_cmd("swayosd-server")   -- volume / brightness bar (fnkeys.lua)
    hl.exec_cmd("waybar")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd(os.getenv("HOME") .. "/.dropbox-dist/dropboxd")
end)

local mainMod = "SUPER"

-- Screenshots (grim + slurp), notification panel, lock
hl.bind("Print",           hl.dsp.exec_cmd([[grim -g "$(slurp)" - | wl-copy]]))
hl.bind("SHIFT + Print",   hl.dsp.exec_cmd([[grim ~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png]]))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("swaync-client -t -sw"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))

-- History: older notifications (also dismissed ones) and everything copied
local scripts = os.getenv("HOME") .. "/.config/hypr/scripts/"
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd(scripts .. "notifications.py show"), { description = "Notification history" })
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd(scripts .. "clipboard.sh menu"),     { description = "Clipboard history" })

-- Shortcut reminder popup: Super + ? (Shift + /), two columns.
-- Edit ~/.config/hypr/shortcuts.txt to change the list ("── Name" lines start sections).
hl.bind(mainMod .. " + SHIFT + slash", hl.dsp.exec_cmd(
    os.getenv("HOME") .. "/.config/hypr/scripts/shortcuts.py"
), { description = "Show shortcut reminder" })

-- "Start floating" for both app menus (Shift + Enter)
require("floatnext")

-- Super + R: fuzzel app menu; replaces the plain fuzzel bind from hyprland.lua
hl.unbind(mainMod .. " + R")
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(scripts .. "fuzzel-apps.sh"), { description = "App menu (fuzzel)" })

-- Super + D: rofi app menu as an icon grid (~/.config/rofi/config.rasi); Super + R stays fuzzel.
-- The app list comes from scripts/rofi-apps.py: Shift + Enter / Shift + click start the app floating.
-- Without rofi installed it only shows a notification saying so.
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(
    [[if command -v rofi >/dev/null; then ]] ..
    [[rofi -modi "apps:$HOME/.config/hypr/scripts/rofi-apps.py,window,run" -show apps; ]] ..
    [[else notify-send 'App grid' 'rofi is not installed: sudo apt install rofi'; fi]]
), { description = "App grid (rofi)" })

-- Alt+Tab: focus the next window on this workspace
hl.bind("ALT + Tab", hl.dsp.window.cycle_next(), { description = "Next window" })

-- Alt+Shift+Tab: focus the previous window on this workspace
hl.bind("ALT + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }), { description = "Previous window" })

-- Thin gaps, borders and corners: 1 px at screen edges, 1 px gaps_in (added on each side, so 2 px between windows)
hl.config({
    general    = { gaps_out = 0, gaps_in = 0, border_size = 2 },
    decoration = { rounding = 0, rounding_power = 1 },
})

-- No Hyprland logo, mascot or "It's like Hypr, but better" line on the background
-- (hyprpaper draws that line too: "splash = false" in hyprpaper.conf)
hl.config({
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0 },
})

-- Window title bars (hyprbars plugin); inactive until the plugin is installed
require("bars")

-- Tabbed windows (Hyprland groups)
require("tabs")

-- Half-screen workspaces: Super + H
require("half")

-- ThinkPad Fn row: volume, mic, brightness (with on-screen bar), display, airplane mode
require("fnkeys")

-- Keyboard layout (us / ru) remembered per window
require("layouts")

-- Per-app window rules (Image Viewer always floating, …)
require("rules")

-- Fixed named workspaces (number + name), edit the list in workspaces.lua
require("workspaces")

-- Ion3-style named workspaces (hypr/scripts/workspace.sh): type part of a name to jump,
-- or a new name to create one. Shift+Enter uses the typed text even if something matches.
local wsScript = os.getenv("HOME") .. "/.config/hypr/scripts/workspace.sh"
hl.bind(mainMod .. " + W",          hl.dsp.exec_cmd(wsScript .. " go"),     { description = "Go to / create named workspace" })
hl.bind(mainMod .. " + SHIFT + W",  hl.dsp.exec_cmd(wsScript .. " move"),   { description = "Move window to named workspace" })
hl.bind(mainMod .. " + CTRL + W",   hl.dsp.exec_cmd(wsScript .. " rename"), { description = "Rename current workspace" })
