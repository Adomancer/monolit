#!/usr/bin/env bash
# Installs, updates, rolls back and removes Monolit in a throwaway home. sudo is a stand-in that only logs.
cd "$(dirname "$0")/.." || exit 1
t=$(mktemp -d); trap 'rm -rf -- "$t"' EXIT
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
mkdir -p "$t/fake" "$t/src" "$t/home/.config/hypr" "$t/run"; chmod 700 "$t/run"
printf '#!/bin/sh\necho "$@" >> "%s/sudo.log"\n' "$t" > "$t/fake/sudo"; chmod +x "$t/fake/sudo"
# A repository made from the files as they are now, with two releases.
git ls-files -co --exclude-standard | tar -cf - -T - | tar -xf - -C "$t/src"
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
g() { git -C "$t/src" -c init.defaultBranch=main "$@" > /dev/null; }
g init; g add -A; g commit -m one; g tag v0.9.0; echo two > "$t/src/two"; g add -A; g commit -m two; g tag v0.10.0; echo three > "$t/src/three"; g add -A; g commit -m three
export HOME=$t/home MONOLIT_REPO=$t/src PATH=$t/fake:$t/home/.local/bin:$PATH XDG_RUNTIME_DIR=$t/run
unset XDG_DATA_HOME XDG_CONFIG_HOME XDG_STATE_HOME XDG_CACHE_HOME WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE DBUS_SESSION_BUS_ADDRESS
h=$HOME/.config/hypr/hyprland.lua; dir=$HOME/.local/share/monolit; printf 'hl.config({ general = { gaps_in = 5 } })\n' > "$h"; cp "$h" "$t/original"
"$t/src/install.sh" --dry-run > "$t/dry.txt"; check "dry run changes nothing" "$(find "$HOME" -type f | wc -l) $(cmp "$h" "$t/original" && echo same)" "1 same"
"$t/src/install.sh" --yes > "$t/1.txt" 2>&1 || cat "$t/1.txt"
check "packages through sudo" "$(grep -c 'install .*quickshell\|-S .*quickshell' "$t/sudo.log")" 1
check "newest release, not v0.9.0 and not main" "$(git -C "$dir" describe --tags)" v0.10.0
check "one line in hyprland.lua" "$(diff "$t/original" "$h" | grep -c monolit.lua)" 1
check "a backup is kept" "$(cmp "$t/original" "$HOME"/.config/hypr/hyprland.lua.before-monolit-* && echo same)" same
"$t/src/install.sh" --no-packages > /dev/null; check "installing twice adds nothing" "$(grep -c monolit.lua "$h")" 1
check "the command works" "$(monolit help | head -1)" "monolit start | stop | restart | status | log"
echo x > "$t/src/four"; g add -A; g commit -m four; g tag v0.11.0
monolit update > /dev/null; check "update" "$(git -C "$dir" describe --tags)" v0.11.0
monolit rollback > /dev/null; check "rollback" "$(git -C "$dir" describe --tags)" v0.10.0
echo edit >> "$dir/shell.qml"; monolit update > /dev/null 2>&1; check "changed files stop an update" "$? $(git -C "$dir" describe --tags)" "1 v0.10.0"; git -C "$dir" checkout -q shell.qml
touch "$dir/mine"; monolit uninstall > /dev/null 2>&1; check "foreign files stop the removal" "$? $(ls "$dir/mine")" "1 $dir/mine"; rm "$dir/mine"
mkdir -p "$HOME/.config/monolit"; echo '{}' > "$HOME/.config/monolit/config.json"
monolit uninstall > /dev/null; check "removed" "$(ls -d "$dir" "$HOME/.local/bin/monolit" 2>/dev/null)" ""
check "hyprland.lua without the line" "$(grep -c monolit "$h") $(grep -c gaps_in "$h")" "0 1"; check "settings stay" "$(cat "$HOME/.config/monolit/config.json")" "{}"
mkdir -p "$dir"; "$t/src/install.sh" --no-packages > /dev/null 2>&1; check "a folder that is not Monolit's is left alone" "$? $(ls -A "$dir")" "1 "; rmdir "$dir"
echo 'this is not lua(' > "$h"; cp "$h" "$t/broken"; "$t/src/install.sh" --no-packages > /dev/null 2>&1; check "a rejected config is put back" "$(cmp "$h" "$t/broken" && echo same)" same
