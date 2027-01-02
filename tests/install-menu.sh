#!/usr/bin/env bash
# Drives the installer's menu with real keys in tmux, in a throwaway home. sudo is a stand-in that only logs.
cd "$(dirname "$0")/.." || exit 1
command -v tmux > /dev/null || { echo "skip the menu: no tmux"; exit 0; }
t=$(mktemp -d); tm() { tmux -L "monolit-$$" -f /dev/null "$@"; }
trap 'tm kill-server 2> /dev/null; rm -rf -- "$t"' EXIT
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
mkdir -p "$t/fake" "$t/src" "$t/home" "$t/run"; chmod 700 "$t/run"
git ls-files -co --exclude-standard | tar -cf - -T - | tar -xf - -C "$t/src"
g() { GIT_CONFIG_GLOBAL=/dev/null git -C "$t/src" -c init.defaultBranch=main -c user.name=t -c user.email=t@t "$@" > /dev/null; }
g init; g add -A; g commit -m one; g tag v0.9.0
# Fails to install while the file "broken" exists.
printf '#!/bin/sh\necho "$@" >> "%s/sudo.log"\ncase "$*" in *install*|*-S*) [ ! -e "%s/broken" ] || { echo "no such package"; exit 1; } ;; esac\n' "$t" "$t" > "$t/fake/sudo"
printf '#!/bin/sh\nexit 22\n' > "$t/fake/curl"; chmod +x "$t"/fake/*
keys() { tm send-keys "$@"; }
# Waits until the screen shows a text, at most ten seconds.
see() { local i; for i in $(seq 100); do tm capture-pane -p | grep -qF -- "$1" && return 0; sleep 0.1; done; echo "FAIL never saw '$1' on the screen:"; tm capture-pane -p; exit 1; }
sh() { keys "clear; $1" Enter; }
env -u HYPRLAND_INSTANCE_SIGNATURE -u WAYLAND_DISPLAY -u DBUS_SESSION_BUS_ADDRESS -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u XDG_STATE_HOME \
    HOME="$t/home" XDG_RUNTIME_DIR="$t/run" MONOLIT_TEST=1 MONOLIT_PACKAGE="$t/none" MONOLIT_REPO="$t/src" PATH="$t/fake:$t/home/.local/bin:/usr/bin:/bin" tmux -L "monolit-$$" -f /dev/null new-session -d -x 90 -y 26 "bash --norc"
h=$t/home/.config/hypr/hyprland.lua
sh "$t/src/install.sh"; see "Not installed yet"; keys Enter; see "What should be installed?"; keys q; see "Nothing was changed."
check "cancelling changes nothing" "$(find "$t/home" -type f | wc -l)" 0
# Through a pipe, the way curl would hand it over.
sh "cat $t/src/install.sh | bash"; see "Not installed yet"; keys Down Enter; see "What should be installed?"; keys Enter; see "Which style"; see "enter preview"; keys Enter; see "would write a new"
check "a preview changes nothing" "$(find "$t/home" -type f | wc -l) $(ls "$t/sudo.log" 2> /dev/null)" "0 "
# The fourth item is screen recording; the style is the second of three.
sh "$t/src/install.sh"; see "Not installed yet"; keys Enter; see "What should be installed?"; keys Down Down Down Space; see "□ Screen recording"; keys Enter; see "Which style"; keys Down Enter; see "Put wallpapers"
check "what is on gets installed" "$(grep -c 'quickshell.*tesseract.*kitty' "$t/sudo.log")" 1
check "what is off does not" "$(grep -c gpu-screen-recorder "$t/sudo.log")" 0
check "the chosen style" "$(node -p 'JSON.parse(require("fs").readFileSync(process.argv[1])).style' "$t/home/.config/monolit/config.json")" carved
check "Hyprland loads Monolit" "$(grep -c -- '-- monolit$' "$h")" 1
touch "$t/broken"; sh monolit; see "v0.9.0, stopped"; keys Down Down Enter; see "What should be installed?"; keys Enter; see "could not be installed"
check "a failed step shows why" "$(tm capture-pane -p | grep -c '^    no such package')" 1
sh "stty -a | grep -c ' icanon.* iexten\| echo '; echo e''nd"; see end
check "the terminal works as before" "$(tm capture-pane -p | grep -c '^[1-9]$') $(tm display -p '#{alternate_on}#{cursor_flag}')" "1 01"
tm resize-window -x 40 -y 12; sh monolit; see "Uninstall"; keys C-c; see '$'
tm resize-window -x 90 -y 26; sh monolit; see "v0.9.0"; keys Up Enter; see "Uninstall Monolit?"; keys Enter; see "Monolit is removed."
check "uninstalling keeps the settings" "$(ls -d "$t/home/.local/share/monolit" 2> /dev/null) $(ls "$t/home/.config/monolit/config.json")" " $t/home/.config/monolit/config.json"
