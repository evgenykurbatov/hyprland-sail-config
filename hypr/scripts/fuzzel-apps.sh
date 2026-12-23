#!/bin/sh
# App menu (Super + R): Enter starts the app, Shift + Enter starts it floating (floatnext.lua).
#
# fuzzel starts the app itself and only then reports, by its exit code, which key was used.
# So it starts apps through this script ("run"), which first waits for that code.
set -u

if [ "${1:-}" = run ]; then   # run <command…>, called by fuzzel
    shift
    i=0
    while [ ! -s "$FUZZEL_APPS_DIR/code" ] && [ $i -lt 100 ]; do sleep 0.02; i=$((i + 1)); done
    if [ "$(cat "$FUZZEL_APPS_DIR/code" 2>/dev/null)" = 11 ]; then
        hyprctl eval 'float_next()' >/dev/null
    fi
    unset FUZZEL_APPS_DIR
    exec "$@"
fi

FUZZEL_APPS_DIR=$(mktemp -d "$XDG_RUNTIME_DIR/fuzzel-apps.XXXXXX") || exit 1
export FUZZEL_APPS_DIR
fuzzel --config="$HOME/.config/fuzzel/apps.ini" --launch-prefix="$0 run"
echo $? >"$FUZZEL_APPS_DIR/code"
sleep 3   # let "run" read it
rm -rf "$FUZZEL_APPS_DIR"
