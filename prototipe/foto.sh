#!/usr/bin/env bash
# Memotret satu file QML di Hyprland terpisah. Pakai: foto.sh FILE.qml KELUARAN.png [DETIK]
cd "$(dirname "$0")/.." || exit 1
if [ -z "$MONOLIT_UJI" ]; then MONOLIT_UJI=1 timeout -k 2 25 dbus-run-session "$0" "$@" > /dev/null 2>&1 < /dev/null; exit; fi
rt=$XDG_RUNTIME_DIR; a=$(ls "$rt"/hypr); w=$(ls "$rt" | grep -E '^wayland-[0-9]+$')
Hyprland --config "$PWD/prototipe/uji-hypr.lua" & hp=$!
trap 'kill $p $hp; sleep .5; kill -9 $hp' EXIT
for _ in $(seq 50); do sleep .1; wl=$(ls "$rt" | grep -E '^wayland-[0-9]+$' | grep -vxF "$w" | head -1); [ -n "$wl" ] && break; done
[ -n "$wl" ] || exit 1
export WAYLAND_DISPLAY=$wl HYPRLAND_INSTANCE_SIGNATURE=$(ls "$rt"/hypr | grep -vxF "$a" | head -1)
sleep .8; qs -p "$1" --no-color & p=$!
sleep "${3:-1.5}"; grim "$2"
