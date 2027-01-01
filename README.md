# hyprland-sail-config

Hyprland desktop config for `sail` (Debian, Hyprland 0.57, Lua config).

## Layout

| In repo | Linked as | How |
|---|---|---|
| `hypr/` | `~/.config/hypr` | whole folder |
| `waybar/` | `~/.config/waybar` | whole folder |
| `fuzzel/` | `~/.config/fuzzel` | whole folder (app menu, Super + R) |
| `rofi/` | `~/.config/rofi` | whole folder (app grid, Super + D) |
| `swaync/` | `~/.config/swaync` | whole folder (notifications) |
| `fontconfig/60-hyprland-sail.conf` | `~/.config/fontconfig/conf.d/60-hyprland-sail.conf` | drop-in, sits next to your own `fonts.conf` |
| `environment.d/60-hyprland-sail-locale.conf` | `~/.config/environment.d/60-hyprland-sail-locale.conf` | drop-in |
| `packages.txt` | | Debian packages, including plugins |

Inside `hypr/` (load order: [`hypr/README.md`](hypr/README.md)):

- `hyprland.lua`: the upstream example config (monitor, look, default binds)
- `local.lua`: personal changes: keyboard, locale, autostart, gaps
- `keymap.xkb`: the keyboard map: layouts (us / ru), Super + Space, Right Alt + M as Greek prefix; check with `scripts/keymap-check.py`
- `tabs.lua`: tabbed windows (Hyprland groups)
- `half.lua`: Super + H, keep a window or tab group in the left half of the workspace
- `layouts.lua`: keyboard layout (us / ru) remembered per window; new windows start in us
- `floatnext.lua`: Shift + Enter in the app menus (Super + R, Super + D) starts the app floating
- `rules.lua`: per-app window rules (apps that always float, …)
- `keybindings.lua`: all personal keybindings, including the ThinkPad Fn row (F7–F9, swayosd bar); has a commented-out example of chained ones (Super + X, W, F)
- `workspaces.lua`: fixed named workspaces (number + name), always present
- `bars.lua`: window title bars (hyprbars plugin), skipped if the plugin isn't installed
- `hyprlock.conf`: lock screen
- `hyprpaper.conf`: desktop background
- `keybindings.txt`: list shown by Super + ? (two columns, via `scripts/keybindings.py`); update it when binds change. Lines starting with `──` begin a section

## Install on a new machine

```sh
sudo apt install $(grep -v '^#' packages.txt)
./install.sh
```

`install.sh` creates the links. Anything already in the way is renamed to `*.bak-<date>`, not deleted.

## After editing

| Changed | Apply with |
|---|---|
| `hypr/*.lua` | saved files reload on their own, or `hyprctl reload` |
| `hypr/keymap.xkb` | `hypr/scripts/keymap-reload.sh` (a plain reload keeps the old keymap) |
| `waybar/*` | `pkill -SIGUSR2 waybar` |
| `fuzzel/*` | nothing, next time the menu opens |
| `rofi/*` | nothing, next time the grid opens |
| `swaync/*` | `swaync-client -R` |
| `fontconfig/*` | `fc-cache -f`, then restart apps |
| `environment.d/*` | log out and back in |
