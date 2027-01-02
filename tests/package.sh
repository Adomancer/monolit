#!/usr/bin/env bash
# Monolit as a package: what goes into it, and how setup, update and uninstall behave then. Runs in a throwaway home.
cd "$(dirname "$0")/.." || exit 1
t=$(mktemp -d); trap 'rm -rf -- "$t"' EXIT
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
mkdir -p "$t/fake" "$t/home/.config/hypr" "$t/run"; chmod 700 "$t/run"
for p in sudo git gsettings; do printf '#!/bin/sh\necho "%s $@" >> "%s/calls"\nexit 1\n' $p "$t" > "$t/fake/$p"; chmod +x "$t/fake/$p"; done
packaging/files.sh "$t/pkg" 1.2.3; root=$t/pkg/usr/share/monolit
check "everything the shell names is in it" "$(grep -rhoE 'tools/[a-z-]+\.(sh|py)' "$root" --include=*.qml --include=monolit | sort -u | while read -r f; do [ -e "$root/$f" ] || echo "$f"; done)" ""
check "the tests are not" "$(find "$t/pkg" -name '*test*' -o -name 'nested*' -o -name showcase | head -3)" ""
check "anyone can read it, only root can write" "$(find "$t/pkg/usr" ! -type l \( ! -perm -a+r -o -perm /go+w \) | head -3)" ""
unset XDG_DATA_HOME XDG_CONFIG_HOME XDG_STATE_HOME XDG_CACHE_HOME WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE DBUS_SESSION_BUS_ADDRESS
export HOME=$t/home PATH=$t/fake:$PATH XDG_RUNTIME_DIR=$t/run MONOLIT_TEST=1
h=$HOME/.config/hypr/hyprland.lua; printf 'hl.config({ general = { gaps_in = 5 } })\n' > "$h"; cp "$h" "$t/original"; m=$root/bin/monolit
"$m" setup --no-packages > "$t/1.txt" 2>&1 || cat "$t/1.txt"
check "setup adds the line of the package" "$(grep -- '-- monolit$' "$h")" "dofile(\"$root/hypr/monolit.lua\") -- monolit"
check "with a backup" "$(cmp "$t/original" "$h".before-monolit-* && echo same)" same
check "nothing is downloaded or linked" "$(ls -d "$HOME/.local/share/monolit" "$HOME/.local/bin/monolit" "$t/calls" 2> /dev/null)" ""
"$m" setup --no-packages > /dev/null; check "twice adds nothing" "$(grep -c monolit.lua "$h")" 1
"$m" update > "$t/2.txt" 2>&1; check "updates are left to the package manager" "$? $(grep -c 'v1.2.3 from a package' "$t/2.txt")" "1 1"
check "looking says it is a package" "$("$root/tools/update.sh" look)" "package v1.2.3"
MONOLIT_PACKAGE=$root ./install.sh --no-packages > "$t/3.txt" 2>&1; check "no second copy next to a package" "$? $(grep -c 'monolit setup' "$t/3.txt")" "1 1"
"$m" uninstall > /dev/null 2>&1; check "uninstall takes out the line and leaves the files" "$(grep -c monolit "$h") $(cat "$root/packaged")" "0 v1.2.3"
mkdir -p "$HOME/.local/share/monolit"; "$m" setup --no-packages > /dev/null 2>&1; check "an installed copy has to go first" "$? $(grep -c monolit "$h")" "1 0"
