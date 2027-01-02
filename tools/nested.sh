#!/usr/bin/env bash
# Runs a script inside a separate Hyprland, away from the live session.
# Usage: tools/nested.sh SCRIPT [ARGS...]     The script gets $SCREEN and a throwaway $MONOLIT_CONFIG_DIR.
# Audio, brightness and network are still the real ones: put back whatever a script changes.
if [ -z "${MONOLIT_NESTED:-}" ]; then
    out=$(mktemp)
    MONOLIT_NESTED=$out timeout -k 2 "${NESTED_TIMEOUT:-40}" dbus-run-session --config-file="$(dirname "$0")/nested-bus.conf" "$0" "$@" > /dev/null 2>&1 < /dev/null
    code=$?; cat "$out"; rm -f "$out"; exit $code
fi
root=$(cd "$(dirname "$0")/.." && pwd)
# A private runtime folder: sessions can run side by side and never see the live shell.
# Its name is short because socket paths may not exceed 108 characters.
live=$XDG_RUNTIME_DIR; rt=$(mktemp -d "$live/mt.XXX"); chmod 700 "$rt"
for s in pipewire-0 pipewire-0-manager pulse; do [ -e "$live/$s" ] && ln -s "$live/$s" "$rt/$s"; done
export XDG_RUNTIME_DIR=$rt WAYLAND_DISPLAY=$live/$WAYLAND_DISPLAY; unset HYPRLAND_INSTANCE_SIGNATURE
Hyprland --config "$root/tools/nested.lua" & hypr=$!
export MONOLIT_TEST=1 MONOLIT_CONFIG_DIR; MONOLIT_CONFIG_DIR=$(mktemp -d)
export MONOLIT_STATE_DIR=$MONOLIT_CONFIG_DIR MONOLIT_CACHE_DIR=$MONOLIT_CONFIG_DIR/cache CLIPHIST_DB_PATH=$MONOLIT_CONFIG_DIR/clips.db
trap '"$root/bin/monolit" stop; kill $hypr; sleep .4; kill -9 $hypr; rm -rf "$MONOLIT_CONFIG_DIR" "$rt"' EXIT
for _ in $(seq 50); do
    sleep .1
    sock=$(ls "$rt" | grep -E '^wayland-[0-9]+$' | head -1)
    sig=$(ls "$rt/hypr" 2>/dev/null | head -1)
    [ -n "$sock" ] && [ -n "$sig" ] && break
done
[ -n "$sock" ] && [ -n "$sig" ] || { echo "nested Hyprland did not start" >> "$MONOLIT_NESTED"; exit 1; }
export WAYLAND_DISPLAY=$sock HYPRLAND_INSTANCE_SIGNATURE=$sig SCREEN=TEST
sleep .5
hyprctl output create headless TEST
window=$(hyprctl monitors -j | python3 -c 'import json,sys; print(next(m["name"] for m in json.load(sys.stdin) if m["name"]!="TEST"))')
hyprctl eval "hl.monitor({ output = '$window', disabled = true })"
sleep .5; hyprctl dismissnotify
bash "$@" >> "$MONOLIT_NESTED" 2>&1
