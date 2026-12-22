#!/bin/sh
# Airplane mode (F8): if any radio is on, block them all; otherwise unblock them all.
# Uses rfkill (/dev/rfkill is writable by the logged-in user); shows the result with swayosd.

# rfkill lives in /usr/sbin, which isn't on a normal user's PATH
PATH=$PATH:/usr/sbin:/sbin

show() {  # show <message> <icon>
    if command -v swayosd-client >/dev/null; then
        swayosd-client --custom-message "$1" --custom-icon "$2"
    else
        notify-send -i "$2" "$1"
    fi
}

if ! command -v rfkill >/dev/null; then
    notify-send 'Airplane mode' 'rfkill is not installed: sudo apt install rfkill'
    exit 1
fi

if rfkill -n -o SOFT | grep -q '^unblocked'; then
    rfkill block all && show "Airplane mode on" airplane-mode-symbolic
else
    rfkill unblock all && show "Airplane mode off" network-wireless-symbolic
fi
