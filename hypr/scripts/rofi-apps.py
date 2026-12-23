#!/usr/bin/python3 -I
"""App list for rofi's script mode (Super + D), in place of rofi's built-in drun.

  Enter / click                 start the app (tiled, as usual)
  Shift + Enter / Shift + click start it floating and centered (rofi kb-custom-1, see
                                rofi/config.rasi)

rofi runs this script with no argument to get the list, then again with the chosen row;
ROFI_RETV says how it was chosen (1 = Enter, 10 = kb-custom-1) and ROFI_INFO carries the
.desktop file path. Apps are sorted by how often they were started here
(~/.cache/rofi-apps-history.json), then by name.

Floating is done by float_next() in hypr/floatnext.lua, which also covers apps that are already
running and open the new window from the old process (GNOME Console, Nautilus, …).
"""
import configparser
import json
import os
import shlex
import shutil
import subprocess
import sys

HOME = os.path.expanduser("~")
HISTORY = os.path.join(os.environ.get("XDG_CACHE_HOME", f"{HOME}/.cache"), "rofi-apps-history.json")
DESKTOPS = set(os.environ.get("XDG_CURRENT_DESKTOP", "Hyprland").split(":"))


def app_dirs():
    data_home = os.environ.get("XDG_DATA_HOME", f"{HOME}/.local/share")
    data_dirs = os.environ.get("XDG_DATA_DIRS", "/usr/local/share:/usr/share").split(":")
    return [os.path.join(d, "applications") for d in [data_home, *data_dirs] if d]


def read_entry(path):
    cp = configparser.ConfigParser(interpolation=None, strict=False)
    cp.optionxform = str
    try:
        cp.read(path, encoding="utf-8")
        return dict(cp["Desktop Entry"])
    except (configparser.Error, KeyError, UnicodeDecodeError):
        return None


def visible(e):
    if e.get("Type") != "Application" or "Exec" not in e:
        return False
    if e.get("NoDisplay") == "true" or e.get("Hidden") == "true":
        return False
    only = set(filter(None, e.get("OnlyShowIn", "").split(";")))
    if only and not only & DESKTOPS:
        return False
    if set(filter(None, e.get("NotShowIn", "").split(";"))) & DESKTOPS:
        return False
    try_exec = e.get("TryExec")
    return not try_exec or shutil.which(try_exec) is not None


def entries():
    """desktop id -> (path, entry); earlier dirs win, as in the XDG spec."""
    found = {}
    for d in app_dirs():
        for root, _, files in os.walk(d):
            for f in files:
                if not f.endswith(".desktop"):
                    continue
                path = os.path.join(root, f)
                did = os.path.relpath(path, d).replace("/", "-")
                if did in found:
                    continue
                e = read_entry(path)
                found[did] = (path, e) if e and visible(e) else None
    return {k: v for k, v in found.items() if v}


def load_history():
    try:
        with open(HISTORY) as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def save_history(h):
    os.makedirs(os.path.dirname(HISTORY), exist_ok=True)
    tmp = HISTORY + ".tmp"
    with open(tmp, "w") as f:
        json.dump(h, f)
    os.replace(tmp, HISTORY)


def row(text, **props):
    """One rofi row: text, then \\0key\\x1fvalue properties."""
    clean = lambda s: s.replace("\n", " ").replace("\0", "").replace("\x1f", "")
    extra = "\x1f".join(f"{k}\x1f{clean(v)}" for k, v in props.items() if v)
    return clean(text) + ("\0" + extra if extra else "")


def list_apps():
    print("\0prompt\x1fApps")
    print("\0use-hot-keys\x1ftrue")   # pass Shift+Enter (kb-custom-1) to this script
    print("\0no-custom\x1ftrue")      # typed text that matches nothing does nothing
    hist = load_history()
    apps = sorted(entries().values(), key=lambda pe: (-hist.get(pe[0], 0), pe[1].get("Name", "").lower()))
    for path, e in apps:
        meta = " ".join(e.get(k, "").replace(";", " ") for k in ("GenericName", "Categories", "Keywords"))
        print(row(e.get("Name", os.path.basename(path)), icon=e.get("Icon", ""), meta=meta, info=path))


def command(path, e):
    """Exec line with the field codes expanded, as a shell command."""
    out = []
    for arg in shlex.split(e["Exec"]):
        if arg in ("%f", "%F", "%u", "%U", "%d", "%D", "%n", "%N", "%v", "%m"):
            continue
        if arg == "%i":
            out += ["--icon", e["Icon"]] if e.get("Icon") else []
            continue
        arg = arg.replace("%c", e.get("Name", "")).replace("%k", path).replace("%%", "%")
        out.append(arg)
    cmd = shlex.join(out)
    if e.get("Terminal") == "true":
        cmd = "x-terminal-emulator -e " + shlex.join(["sh", "-c", cmd])
    cmd = "exec " + cmd
    if e.get("Path"):
        cmd = f"cd {shlex.quote(e['Path'])} && {cmd}"
    return cmd


def launch(path, floating):
    e = read_entry(path)
    if not e or "Exec" not in e:
        return
    if floating:
        subprocess.run(["hyprctl", "eval", "float_next()"], stdout=subprocess.DEVNULL, check=False)
    lua_cmd = json.dumps(command(path, e))   # a JSON string is a valid Lua string literal here
    subprocess.run(["hyprctl", "dispatch", f"hl.dsp.exec_cmd({lua_cmd})"],
                   stdout=subprocess.DEVNULL, check=False)
    hist = load_history()
    hist[path] = hist.get(path, 0) + 1
    save_history(hist)


def main():
    retv = int(os.environ.get("ROFI_RETV", "0"))
    info = os.environ.get("ROFI_INFO", "")
    if retv == 0:
        list_apps()
    elif retv in (1, 10) and info:
        launch(info, floating=(retv == 10))
    # printing nothing after a choice closes rofi


if __name__ == "__main__":
    main()
