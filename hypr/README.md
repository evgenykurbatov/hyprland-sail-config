# hypr/: load order

Hyprland reads only `~/.config/hypr/hyprland.lua` (a link to this folder). Every other Lua file
runs because something `require`s it. Everything runs top to bottom, once per start or reload.

```
Hyprland start / reload
│
└─ hyprland.lua                      upstream example config (leave as is)
   ├─  1. MONITORS
   ├─  2. MY PROGRAMS                terminal = kgx, menu = fuzzel, …
   ├─  3. AUTOSTART                  (examples, commented out)
   ├─  4. ENVIRONMENT VARIABLES      XCURSOR_SIZE, HYPRCURSOR_SIZE
   ├─  5. LOOK AND FEEL              gaps, borders, rounding, animations
   ├─  6. MISC / LAYERS / INPUT
   ├─  7. KEYBINDINGS                Super+Q/R/E/C…, Super+1…0
   ├─  8. WINDOWS AND WORKSPACES     window rules
   │
   └─  9. require("local")           ── last line
          │
          └─ local.lua               personal changes
             ├─ a. keyboard (us,ru)
             ├─ b. hl.env LANG, QT, Electron, XDG…
             ├─ c. hl.on("hyprland.start", …)         registered now, runs later ★
             ├─ d. gaps / border / rounding override
             │
             ├─ e. require("bars")
             │     └─ bars.lua               hyprbars plugin and settings; returns toggle()
             │                               (only a notice if the plugin is missing)
             ├─ f. require("tabs")
             │     └─ tabs.lua               group settings, tab bar look
             │
             ├─ g. require("half")
             │     └─ half.lua               master layout settings; returns toggle()
             │
             ├─ h. require("layouts")
             │     └─ layouts.lua            us / ru per window (focus events)
             │
             ├─ i. require("rules")
             │     └─ rules.lua              per-app window rules (Loupe floats)
             │
             ├─ j. require("workspaces")
             │     └─ workspaces.lua         fixed workspaces: 1 web, 2 tg, 3 obs
             │
             ├─ k. require("floatnext")
             │     └─ floatnext.lua          float_next() for Shift+Enter in the app menus
             │
             └─ l. require("keybindings")    ── last: uses bars.toggle and half.toggle
                   └─ keybindings.lua        all personal binds: apps, windows, tabs,
                                             workspaces, screenshots, Fn row (replaces upstream
                                             F1–F6 if swayosd is installed);
                                             example of chained ones, commented out

★ after the config has loaded, on first start only (not on reload):
  hyprland.start → dbus env, polkit agent, keyring, swaync, clipboard.sh, swayosd-server,
                   waybar, hypridle, hyprpaper, nm-applet, blueman, dropbox
```

## What the order means

- **Later wins.** `local.lua` runs after everything in `hyprland.lua`, so its settings override
  the upstream ones (the gaps in step d beat step 5). Inside `local.lua`, a setting made
  later replaces anything set earlier.
- **A key bound twice fires both bindings.** `hyprctl binds` shows them; give every key one owner.
- **`require` loads a file once per run.** A reload re-reads the whole chain from the top.
- **Adding a file:** create `hypr/<topic>.lua` and add `require("<topic>")` to `local.lua`.

## Not part of the Lua chain

- `scripts/workspace.sh`, `scripts/keybindings.py`, `scripts/airplane.sh`, `scripts/mic-mute.sh`: run only when their keys are pressed.
- `scripts/rofi-apps.py`: the app list rofi shows on Super + D; starts the chosen app, floating on
  Shift + Enter / Shift + click. Usage counts for sorting: `~/.cache/rofi-apps-history.json`.
- `scripts/notifications.py`: `log` is run by swaync for every notification (`swaync/config.json`),
  `show` is Super + Shift + N. History: `~/.local/state/hyprland-sail/notifications.jsonl`.
- `scripts/clipboard.sh`: `watch` runs from login and feeds cliphist, `menu` is Super + Shift + V,
  `bar` is the Waybar clipboard icon.
- `float_next()` in `floatnext.lua` is called through
  `hyprctl eval` by `scripts/fuzzel-apps.sh` (Super + R) and `scripts/rofi-apps.py`.
- `keybindings.txt`: read by `scripts/keybindings.py` (Super + ?).
- `hyprlock.conf`, `hyprpaper.conf`: read by hyprlock and hyprpaper themselves.
- `monitors.conf`, `workspaces.conf`: written by nwg-displays in the old hyprlang format; the
  Lua config ignores them.
