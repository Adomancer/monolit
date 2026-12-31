#!/usr/bin/env bash
# Menguji lockscreen di Hyprland terpisah. Tidak menyentuh sesi yang sedang dipakai.
# Pakai: uji-lock.sh FOLDER_HASIL
cd "$(dirname "$0")/.." || exit 1
hasil=$1; asli=$HYPRLAND_INSTANCE_SIGNATURE; rt=$XDG_RUNTIME_DIR
sebelum=$(ls "$rt"/hypr); wsebelum=$(ls "$rt" | grep -E '^wayland-[0-9]+$')
Hyprland --config "$PWD/prototipe/uji-hypr.lua" > "$hasil/hypr.log" 2>&1 & hp=$!
trap 'kill $hp 2>/dev/null; sleep 1; kill -9 $hp 2>/dev/null' EXIT
for _ in $(seq 50); do sleep .1
  sig=$(ls "$rt"/hypr | grep -vxF "$sebelum" | head -1); wl=$(ls "$rt" | grep -E '^wayland-[0-9]+$' | grep -vxF "$wsebelum" | head -1)
  [ -n "$sig" ] && [ -n "$wl" ] && break; done
if [ -z "$sig" ] || [ -z "$wl" ] || [ "$sig" = "$asli" ]; then echo "GAGAL: Hyprland uji tidak menyala"; tail -5 "$hasil/hypr.log"; exit 1; fi
export WAYLAND_DISPLAY=$wl HYPRLAND_INSTANCE_SIGNATURE=$sig
st() { echo "$1: locked=$(hyprctl -i "$sig" locked)"; grim "$hasil/$2.png" 2>&1; }
sleep 2; st "0 sebelum dikunci" 0
MULAI=$(date +%s%3N) PAM=tolak qs -p proto-lock.qml --no-color > "$hasil/lock1.log" 2>&1 & lp=$!
sleep 3.5; grep -a LOCK "$hasil/lock1.log"; st "1 terkunci, password ditolak" 1
kill -9 $lp; sleep 1; st "2 proses lock dimatikan paksa" 2
MULAI=$(date +%s%3N) PAM=terima timeout 8 qs -p proto-lock.qml --no-color > "$hasil/lock2.log" 2>&1
grep -a LOCK "$hasil/lock2.log"; sleep .5; st "3 lock baru, password diterima" 3
