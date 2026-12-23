#!/usr/bin/python3 -I
"""Notification history that survives dismissing, logging out and rebooting.

  notifications.py log    save one notification; swaync runs this for each one
                          (swaync/config.json) and passes it in SWAYNC_* variables
  notifications.py show   list them in fuzzel, newest first (Super + Shift + N);
                          typing searches the full text, Enter copies the notification

Kept in ~/.local/state/hyprland-sail/notifications.jsonl, readable only by you, last 500.
Delete that file to clear the history.
"""
import fcntl
import html
import json
import os
import re
import subprocess
import sys
import textwrap
import time

KEEP = 500
WIDTH = 100
STATE = os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state")
FILE = os.path.join(STATE, "hyprland-sail", "notifications.jsonl")


def read(f):
    entries = []
    for line in f:
        try:
            entries.append(json.loads(line))
        except ValueError:
            pass   # half-written line, e.g. after a power cut
    return entries


def log():
    env = os.environ.get
    entry = {
        "time": int(time.time()),
        "id": env("SWAYNC_ID", ""),
        "app": env("SWAYNC_APP_NAME") or env("SWAYNC_DESKTOP_ENTRY") or "?",
        "summary": env("SWAYNC_SUMMARY", ""),
        "body": env("SWAYNC_BODY", ""),
    }
    os.makedirs(os.path.dirname(FILE), mode=0o700, exist_ok=True)
    fd = os.open(FILE, os.O_RDWR | os.O_CREAT, 0o600)
    with open(fd, "r+", encoding="utf-8", errors="replace") as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        entries = read(f)
        # An app updating its own notification (progress, song title) replaces the last entry
        replaces = env("SWAYNC_REPLACES_ID", "0")
        if entries and replaces not in ("", "0") and entries[-1]["app"] == entry["app"] \
                and entries[-1]["id"] in (replaces, entry["id"]):
            entries.pop()
        entries.append(entry)
        f.seek(0)
        f.truncate()
        f.writelines(json.dumps(e, ensure_ascii=False) + "\n" for e in entries[-KEEP:])


def plain(text):
    """Notification bodies may contain simple HTML markup."""
    text = re.sub(r"<br\s*/?>", "\n", text)
    return html.unescape(re.sub(r"</?(b|i|u|a|img)\b[^>]*>", "", text)).strip()


def show():
    try:
        with open(FILE, encoding="utf-8", errors="replace") as f:
            fcntl.flock(f, fcntl.LOCK_SH)
            entries = read(f)[::-1]
    except FileNotFoundError:
        entries = []

    # Columns: entry number, shown text, searched text (whole notification, so that
    # a search keeps all rows of a match together)
    rows = []
    today = time.strftime("%d %b")
    for i, e in enumerate(entries):
        body = plain(e["body"])
        day, clock = time.strftime("%d %b|%H:%M", time.localtime(e["time"])).split("|")
        when = clock if day == today else f"{day} {clock}"
        head = " ".join(f"{when}  {e['app']}: {e['summary']}".split())
        lines = textwrap.wrap(head, WIDTH, subsequent_indent="      ")
        for part in body.splitlines():
            lines += textwrap.wrap(part, WIDTH, initial_indent="      ", subsequent_indent="      ")
        search = " ".join(f"{head} {body}".split())
        rows += [f"{i}\t{line.expandtabs()}\t{search}" for line in lines]

    pick = subprocess.run(
        ["fuzzel", "--dmenu", "--prompt=Notifications: ", "--no-sort",
         "--placeholder=" + ("type to search, Enter copies" if rows else "nothing saved yet"),
         "--with-nth=2", "--match-nth=3", "--accept-nth=1", "--only-match",
         f"--width={WIDTH + 2}", "--lines=30"],
        input="".join(r + "\n" for r in rows), text=True, stdout=subprocess.PIPE,
    ).stdout.strip()
    if pick.isdigit():
        e = entries[int(pick)]
        text = "\n".join(filter(None, [e["summary"], plain(e["body"])]))
        subprocess.run(["wl-copy"], input=text, text=True)


if sys.argv[1:] == ["log"]:
    log()
elif sys.argv[1:] == ["show"]:
    show()
else:
    sys.exit(f"usage: {sys.argv[0]} log|show")
