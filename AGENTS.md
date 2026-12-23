# AGENTS.md

Instructions for coding agents working in this repo. Read `README.md` for the layout.

This repo is the live Hyprland desktop config for the machine `sail` (Debian, Hyprland 0.57,
**Lua config**). Its folders are symlinked into `~/.config` by `install.sh`, so every edit here
takes effect on the running desktop.

## Rule: every keybinding goes into `hypr/keybindings.txt`

Whenever you add, change, or remove a key binding, a mouse binding, or a gesture, in any file
(`hypr/*.lua`, Waybar click actions, fuzzel keys, and so on), update `hypr/keybindings.txt` in the
same change. That file is the list the user sees with **Super + ?**, so it must always match the
config. A binding that isn't listed there doesn't count as done.

Exception: the user removed these on purpose, so don't add them back:

- keys whose function is printed on the keyboard (F1–F9, `Fn + Esc`, media keys)
- the terminal's own keybindings (new tab, copy / paste, zoom)

Format:

- `── <Section>` starts a section. Current sections, in order: Apps, Windows, Tabs, Workspaces,
  System. Put a keybinding in the section it belongs to; add a new section only if
  none fits. Don't draw the rule (`───`) yourself: `scripts/keybindings.py` draws it.
- Each entry is the keys, padded with spaces so the description starts at **column 24** (keys
  column 23 characters wide), then a short description:
  ```
  Super + Shift + W      Move window to named workspace
  ```
- Write keys the way the list already does: `Super`, `Shift`, `Ctrl`, `Alt`, joined by ` + `;
  `Arrows`, `1…0`, `Left-drag`, `Mouse wheel`. Keep descriptions under about 35 characters.
- Put the entry next to related ones, not at the end of the file.

Check it after editing:

```sh
~/.config/hypr/scripts/keybindings.py   # opens the popup; Esc closes it
```

`keybindings.py` splits the sections into two columns by itself, so you don't need to balance them.

## Where things go

| What | Where |
|---|---|
| Keybindings | `hypr/keybindings.lua`, all of them; a function that belongs to a topic is returned by that topic's file (`require("half").toggle`) |
| Personal Hyprland settings, autostart | `hypr/local.lua`, or a new `hypr/<topic>.lua` loaded with `require("<topic>")` from `local.lua` (see `tabs.lua`, `bars.lua`) |
| Helper scripts | `hypr/scripts/`, executable, called by absolute path via `os.getenv("HOME") .. "/.config/hypr/scripts/..."` |
| Config for another app that belongs to this desktop | a new top-level folder, plus a `link` line in `install.sh` and a row in `README.md` |
| Settings for a tool the user also configures (fontconfig, environment.d, …) | a numbered drop-in (`60-hyprland-sail*.conf`) in that tool's `.d` folder, never the user's main file |
| Debian packages, including Hyprland plugins | `packages.txt` |

In Lua files, comment out blocks of code with a block comment (`--[[` … `--]]`), not with `--` on
every line. Explanations stay as normal `--` comments.

Leave `hypr/hyprland.lua` alone (it's the upstream example config); put overrides in `local.lua`,
which loads after it.

## Hyprland Lua API

- API reference: `/usr/share/hypr/stubs/hl.meta.lua`. Dispatchers are `hl.dsp.*`, binds are
  `hl.bind(keys, dispatcher_or_function, { description = "..." })`. Give every bind a description.
- The stubs don't list dispatcher arguments. Find them by calling the dispatcher with a bad
  argument; the error names the valid ones:
  `hyprctl dispatch 'hl.dsp.window.move({ bogus = 1 })'`.
  Don't test with calls that change the user's windows or workspaces unless you undo them right away.
- From a script, run dispatchers as `hyprctl dispatch '<lua expression>'`. Quote user-supplied
  strings as Lua literals (`jq -Rs .` does this); never paste raw input into the expression.

## Verify every change

`hyprctl` needs the session's instance signature when run outside the desktop:

```sh
export HYPRLAND_INSTANCE_SIGNATURE=$(ls -t /run/user/$(id -u)/hypr/ | head -1)
hyprctl reload && sleep 1 && hyprctl configerrors     # must print nothing
hyprctl binds -j | jq -c '.[] | select(.description != "") | {modmask, key, description}'
```

- Waybar: `pkill -SIGUSR2 waybar` reloads it.
- fuzzel: no reload needed.
- fontconfig: `fc-cache -f`.
- Don't run `hyprlock` (it locks the user's screen) or kill programs you didn't start.

## Commits

Commit only when the user asks. Use one subject line saying what changed for the user (for
example "Add Ion3-style named workspaces"), with a short body if it helps.
