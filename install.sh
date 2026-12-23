#!/bin/sh
# Link this repo's configs into ~/.config. Safe to run again.
# An existing file or folder that isn't already our link is renamed to *.bak-<date> first.
set -eu

REPO=$(cd "$(dirname "$0")" && pwd)
CFG=${XDG_CONFIG_HOME:-$HOME/.config}
STAMP=$(date +%Y%m%d-%H%M%S)

link() {  # link <path in repo> <target in ~/.config>
    src="$REPO/$1"; dst="$CFG/$2"
    mkdir -p "$(dirname "$dst")"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        echo "ok      $dst"; return
    fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mv "$dst" "$dst.bak-$STAMP"
        echo "backup  $dst -> $dst.bak-$STAMP"
    fi
    ln -s "$src" "$dst"
    echo "linked  $dst -> $src"
}

# Whole folders: these apps belong to this setup
link hypr    hypr
link waybar  waybar
link fuzzel  fuzzel
link rofi    rofi
link swaync  swaync

# Drop-ins: merged with the user's own fonts.conf / environment.d files
link fontconfig/60-hyprland-sail.conf            fontconfig/conf.d/60-hyprland-sail.conf
link environment.d/60-hyprland-sail-locale.conf  environment.d/60-hyprland-sail-locale.conf

command -v fc-cache >/dev/null && fc-cache -f

echo
echo "Packages: sudo apt install \$(grep -v '^#' \"$REPO/packages.txt\")"
echo "Then log out and back in (Super + M)."
