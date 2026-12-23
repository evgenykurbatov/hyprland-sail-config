#!/usr/bin/python3 -I
"""Show ~/.config/hypr/keybindings.txt in fuzzel as two columns (Super + ?).

Lines starting with "──" are section headers. The list is split between two
sections so both columns come out about the same height; headers are drawn
as full-width rules. Typing filters rows, so matching either column keeps a row.
"""
import os
import subprocess

GAP = "    "
HERE = os.path.dirname(os.path.realpath(__file__))
SRC = os.path.join(HERE, "..", "keybindings.txt")

with open(SRC, encoding="utf-8") as f:
    lines = [l.rstrip("\n") for l in f if l.strip()]

# Split into sections: each starts with a header line
sections = []
for line in lines:
    if line.startswith("──") or not sections:
        sections.append([])
    sections[-1].append(line)

# Pick the section boundary that makes the taller column as short as possible
total = sum(len(s) for s in sections)
best, best_height, run = 1, total, 0
for i in range(1, len(sections)):
    run += len(sections[i - 1])
    height = max(run, total - run)
    if height < best_height:
        best, best_height = i, height

left = [l for s in sections[:best] for l in s]
right = [l for s in sections[best:] for l in s]

def width(col):
    return max((len(l) for l in col if not l.startswith("──")), default=20)

wl, wr = width(left), width(right)

def render(line, w):
    if line.startswith("──"):
        title = line.strip("─ ").strip()
        head = f"── {title} "
        return head + "─" * max(0, w - len(head))
    return line

rows = []
for i in range(max(len(left), len(right))):
    a = render(left[i], wl) if i < len(left) else ""
    b = render(right[i], wr) if i < len(right) else ""
    rows.append((a.ljust(wl) + GAP + b).rstrip())

subprocess.run(
    ["fuzzel", "--dmenu", "--prompt=Keybindings: ", "--font=monospace:size=10",
     f"--width={wl + len(GAP) + wr + 2}", f"--lines={len(rows)}"],
    input="\n".join(rows) + "\n", text=True, stdout=subprocess.DEVNULL,
)
