-- ~/.config/hypr/local.lua: loaded by `require("local")` at the end of hyprland.lua
-- (written by user-setup.sh, Migration.md §4.3). Edit freely; it is never overwritten.
-- Hyprland >= 0.55 uses Lua config; API reference: /usr/share/hypr/stubs/hl.meta.lua

-- Keyboard: US + RU, switch with Super+Space; Right Alt + M, then a letter, types the Greek one.
-- All of that is in keymap.xkb (kb_file); kb_layout / kb_options are ignored while it is set.
-- Click to focus by default (follow_mouse = 2: hovering a window only lets you scroll it),
-- and the pointer stays put when the keyboard moves focus (no_warps).
-- Super + Shift + F (keybindings.lua) switches to focus-follows-mouse and back.
-- Touchpad scrolls "naturally" (content moves with the fingers); TrackPoint and mice don't.
hl.config({
    input = {
        kb_file      = os.getenv("HOME") .. "/.config/hypr/keymap.xkb",
        follow_mouse = 2,
        touchpad     = { natural_scroll = true },
    },
    cursor = { no_warps = true },
})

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
    hl.exec_cmd("swayosd-server")   -- volume / brightness bar (Fn row in keybindings.lua)
    hl.exec_cmd("waybar")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd(os.getenv("HOME") .. "/.dropbox-dist/dropboxd")
end)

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

-- Keyboard layout (us / ru) remembered per window
require("layouts")

-- Per-app window rules (Image Viewer always floating, …)
require("rules")

-- Fixed named workspaces (number + name), edit the list in workspaces.lua
require("workspaces")

-- "Start floating" for the app menus (Shift + Enter)
require("floatnext")

-- All personal keybindings; last, because they use functions from the files above
require("keybindings")
