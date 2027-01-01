#!/usr/bin/env python3
"""Compile ~/.config/hypr/keymap.xkb the way Hyprland does and type a few keys through it.

Prints what the Greek prefix (Right Alt + M) + letter gives in each layout; exits 1 if the file doesn't compile.
Only /usr/share/X11/xkb is searched for includes, as in Hyprland (see the note in keymap.xkb).
"""
import ctypes as C, os, sys

PATH = os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "keymap.xkb")
RALT, SHIFT, M, KEYS = 108, 50, 58, {"a": 38, "d": 40, "p": 33, "m": 58}   # evdev code + 8

x = C.CDLL("libxkbcommon.so.0")
for name in ("xkb_context_new", "xkb_keymap_new_from_string", "xkb_state_new"):
    getattr(x, name).restype = C.c_void_p
x.xkb_keymap_layout_get_name.restype = C.c_char_p
V, U = C.c_void_p, C.c_uint32

ctx = V(x.xkb_context_new(1))                       # 1 = no default include paths
x.xkb_context_include_path_append(ctx, b"/usr/share/X11/xkb")
keymap = x.xkb_keymap_new_from_string(ctx, open(PATH, "rb").read(), 1, 0)
if not keymap:
    sys.exit("keymap.xkb does not compile (errors above)")
keymap = V(keymap)

def typed(layout, *keys):
    """Press and release each key in turn (a tuple = held together); return the last text."""
    st = V(x.xkb_state_new(keymap))
    x.xkb_state_update_mask(st, U(0), U(0), U(0), U(0), U(0), U(layout))
    out = ""
    for k in keys:
        chord = k if isinstance(k, tuple) else (k,)
        for code in chord:
            buf = C.create_string_buffer(16)
            x.xkb_state_key_get_utf8(st, U(code), buf, 16)
            out = buf.value.decode()
            x.xkb_state_update_key(st, U(code), 1)
        for code in reversed(chord):
            x.xkb_state_update_key(st, U(code), 0)
    return out

PREFIX = (RALT, M)
for layout in range(x.xkb_keymap_num_layouts(keymap)):
    name = x.xkb_keymap_layout_get_name(keymap, U(layout)).decode()
    cells = []
    for ch, code in KEYS.items():
        cells.append(f"{ch}: {typed(layout, code)} → {typed(layout, PREFIX, code)} {typed(layout, PREFIX, (SHIFT, code))}")
    held = typed(layout, PREFIX, (RALT, KEYS["a"]))          # Right Alt not released in time
    after = typed(layout, PREFIX, KEYS["a"], KEYS["a"])      # the prefix covers one key only
    print(f"{name:14} " + "   ".join(cells) + f"   | Right Alt still down: {held}, next key after: {after}")
