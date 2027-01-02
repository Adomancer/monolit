#!/usr/bin/env bash
# Installs, updates, rolls back and removes Monolit in a throwaway home. sudo is a stand-in that only logs.
cd "$(dirname "$0")/.." || exit 1
t=$(mktemp -d); trap 'rm -rf -- "$t"' EXIT
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
mkdir -p "$t/fake" "$t/src" "$t/home/.config/hypr" "$t/run"; chmod 700 "$t/run"
printf '#!/bin/sh\necho "$@" >> "%s/sudo.log"\n' "$t" > "$t/fake/sudo"; chmod +x "$t/fake/sudo"
printf '#!/bin/sh\nexit 1\n' > "$t/fake/gsettings"; chmod +x "$t/fake/gsettings"   # the real one would change this desktop
# A repository made from the files as they are now, with two releases.
git ls-files -co --exclude-standard | tar -cf - -T - | tar -xf - -C "$t/src"
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
g() { git -C "$t/src" -c init.defaultBranch=main "$@" > /dev/null; }
g init; g add -A; g commit -m one; g tag v0.9.0; echo two > "$t/src/two"; g add -A; g commit -m two; g tag v0.10.0; echo three > "$t/src/three"; g add -A; g commit -m three
export HOME=$t/home MONOLIT_REPO=$t/src PATH=$t/fake:$t/home/.local/bin:$PATH XDG_RUNTIME_DIR=$t/run MONOLIT_TEST=1 MONOLIT_PACKAGE=$t/none
unset XDG_DATA_HOME XDG_CONFIG_HOME XDG_STATE_HOME XDG_CACHE_HOME WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE DBUS_SESSION_BUS_ADDRESS
h=$HOME/.config/hypr/hyprland.lua; dir=$HOME/.local/share/monolit; printf 'hl.config({ general = { gaps_in = 5 } })\n' > "$h"; cp "$h" "$t/original"
"$t/src/install.sh" --dry-run > "$t/dry.txt"; check "dry run changes nothing" "$(find "$HOME" -type f | wc -l) $(cmp "$h" "$t/original" && echo same)" "1 same"
"$t/src/install.sh" --yes > "$t/1.txt" 2>&1 || cat "$t/1.txt"
check "a folder for wallpapers" "$(ls -d "$HOME/Pictures/Wallpapers")" "$HOME/Pictures/Wallpapers"
check "no apps for someone who has a config" "$(grep -c 'kitty\|pipewire' "$t/sudo.log")" 0
check "packages through sudo" "$(grep -c 'install .*quickshell\|-S .*quickshell' "$t/sudo.log")" 1
check "newest release, not v0.9.0 and not main" "$(git -C "$dir" describe --tags)" v0.10.0
check "one line in hyprland.lua" "$(diff "$t/original" "$h" | grep -c monolit.lua)" 1
check "a backup is kept" "$(cmp "$t/original" "$HOME"/.config/hypr/hyprland.lua.before-monolit-* && echo same)" same
"$t/src/install.sh" --no-packages > /dev/null; check "installing twice adds nothing" "$(grep -c monolit.lua "$h")" 1
check "the command works" "$(monolit help | head -1)" "monolit start | stop | restart | status | log"
echo x > "$t/src/four"; g add -A; g commit -m four; g tag v0.11.0
look() { "$dir/tools/update.sh" look; echo $?; }
check "looking finds the newer release and changes nothing" "$(look | tr '\n' ' ')$(git -C "$dir" describe --tags)" "release v0.10.0 v0.11.0 0 v0.10.0"
monolit update > /dev/null; check "update" "$(git -C "$dir" describe --tags)" v0.11.0
check "then there is nothing newer" "$(look | head -1)" "release v0.11.0 v0.11.0"
mv "$t/src" "$t/away"; check "releases out of reach" "$(look) $(monolit update > /dev/null 2>&1; echo $?)" "3 3"; mv "$t/away" "$t/src"
monolit rollback > /dev/null; check "rollback" "$(git -C "$dir" describe --tags)" v0.10.0
echo edit >> "$dir/shell.qml"; monolit update > /dev/null 2>&1; check "changed files stop an update" "$? $(git -C "$dir" describe --tags)" "1 v0.10.0"; check "and looking says so" "$(look | head -1)" "changed v0.10.0"; git -C "$dir" checkout -q shell.qml
touch "$dir/mine"; monolit uninstall > /dev/null 2>&1; check "foreign files stop the removal" "$? $(ls "$dir/mine")" "1 $dir/mine"; rm "$dir/mine"
mkdir -p "$HOME/.config/monolit"; echo '{}' > "$HOME/.config/monolit/config.json"
monolit uninstall > /dev/null; check "removed" "$(ls -d "$dir" "$HOME/.local/bin/monolit" 2>/dev/null)" ""
check "hyprland.lua without the line" "$(grep -c monolit "$h") $(grep -c gaps_in "$h")" "0 1"; check "settings stay" "$(cat "$HOME/.config/monolit/config.json")" "{}"
mkdir -p "$dir"; "$t/src/install.sh" --no-packages > /dev/null 2>&1; check "a folder that is not Monolit's is left alone" "$? $(ls -A "$dir")" "1 "; rmdir "$dir"
if command -v Hyprland > /dev/null; then
    echo 'this is not lua(' > "$h"; cp "$h" "$t/broken"; "$t/src/install.sh" --no-packages > /dev/null 2>&1; check "a rejected config is put back" "$(cmp "$h" "$t/broken" && echo same)" same
else echo "skip a rejected config is put back: no Hyprland"; fi
# No Hyprland config yet: the installer writes one. A stand-in names the keyboard.
printf '#!/bin/sh\nprintf "   X11 Layout: de\\n  X11 Variant: nodeadkeys\\n"\n' > "$t/fake/localectl"; chmod +x "$t/fake/localectl"
rm -rf "$dir" "$HOME/.local/bin/monolit" "$HOME/.config/hypr" "$t/sudo.log"
"$t/src/install.sh" --dry-run > "$t/dry.txt"; check "dry run without a config writes nothing" "$(ls -d "$HOME/.config/hypr" 2>/dev/null) $(grep -c 'would write a new' "$t/dry.txt")" " 1"
# curl hands out a small stand-in for Ski; its sum is wrong, so the first install must refuse it. No /usr/local: a real Ski may be there.
mkdir -p "$t/ski/usr/bin" "$t/ski/usr/share/dbus-1/services"; echo ski > "$t/ski/usr/bin/ski"; echo 'Exec=/usr/bin/ski --portal' > "$t/ski/usr/share/dbus-1/services/a.service"; tar -czf "$t/ski.tar.gz" -C "$t/ski" usr
printf '#!/bin/sh\ncp "%s/ski.tar.gz" "$3"\n' "$t" > "$t/fake/curl"; chmod +x "$t/fake/curl"
plain=$t/fake:$HOME/.local/bin:/usr/bin:/bin
printf '#!/bin/sh\n[ "$3" = iwd ]\n' > "$t/fake/systemctl"; chmod +x "$t/fake/systemctl"
mkdir "$t/apps"; touch "$t/apps/"{firefox,mpv,org.gnome.Papers,org.gnome.Loupe}.desktop; printf '[Default Applications]\nimage/png=mine.desktop\n' > "$HOME/.config/mimeapps.list"
MONOLIT_APPS=$t/apps PATH=$plain "$t/src/install.sh" --yes > "$t/2.txt" 2>&1 || cat "$t/2.txt"
check "a changed Ski is refused, the rest goes on" "$(grep -c 'Ski was not installed' "$t/2.txt") $(grep -c '/usr/local' "$t/sudo.log") $(ls "$dir/install.sh")" "1 0 $dir/install.sh"
check "a new config with Monolit in it" "$(grep -c 'SUPER + Return' "$h") $(grep -c -- '-- monolit$' "$h")" "1 1"
check "apps, fonts and sound are installed too" "$(grep -c 'pipewire.*adw-gtk3*-theme qt6ct qt5ct.*loupe mpv papers' "$t/sudo.log") $(grep -c satty "$t/sudo.log")" "1 0"
check "each app opens its files, but not over a choice made before" "$(grep -E '^(x-scheme-handler/https|application/pdf|image/png|video/mp4)=' "$HOME/.config/mimeapps.list" | sort | tr '\n' ' ')" "application/pdf=org.gnome.Papers.desktop image/png=mine.desktop video/mp4=mpv.desktop x-scheme-handler/https=firefox.desktop "
if command -v kitty > /dev/null; then check "kitty gets Monolit's look" "$(grep -c '^include .*/monolit/' "$HOME/.config/kitty/kitty.conf")" 2; fi
check "services are turned on, without a second network program" "$(grep -o 'enable bluetooth\|enable NetworkManager' "$t/sudo.log") $(grep -c 'stays off because iwd' "$t/2.txt")" "enable bluetooth 1"
check "the keyboard of the system" "$(grep -c 'kb_layout = "de", kb_variant = "nodeadkeys"' "$h")" 1
if command -v Hyprland > /dev/null; then check "Hyprland accepts the new config" "$(Hyprland --verify-config --config "$h" 2>&1 | tail -1)" "config ok"; fi
# Collects every key both files bind, with a stand-in for hl.
lua=$(command -v lua luajit | head -1)
if [ "$lua" ]; then check "no key is bound twice" "$("$lua" - "$h" << 'EOF'
local any; any = setmetatable({}, { __index = function() return any end, __call = function() return any end })
local seen = {}
hl = setmetatable({ bind = function(k) k = k:lower():gsub(" ", ""); if seen[k] then print(k) end; seen[k] = true end }, { __index = any })
dofile(arg[1])
EOF
)" ""; else echo "skip no key is bound twice: no lua"; fi
# With the right sum. sudo only logs, so this stand-in also keeps what would be copied.
( printf '#!/bin/sh\necho "$@" >> "%s/sudo.log"\n[ "$1" != cp ] || cp -r "$4" "%s/copied"\n' "$t" "$t" > "$t/fake/sudo"
  sed "s/^ski_sum=.*/ski_sum=$(sha256sum < "$t/ski.tar.gz" | cut -d' ' -f1)/" "$t/src/install.sh" > "$t/right-sum.sh"
  mv "$h" "$t/kept"; PATH=$plain bash "$t/right-sum.sh" --yes > "$t/3.txt" 2>&1 || cat "$t/3.txt"; mv "$t/kept" "$h" )
check "Ski goes into /usr/local" "$(cat "$t/copied/bin/ski" "$t/copied/share/dbus-1/services/a.service" 2>&1 | tr '\n' ' ')$(grep -c 'cp -r .*/usr/local/$' "$t/sudo.log")" "ski Exec=/usr/local/bin/ski --portal 1"
check "folders open with Ski" "$(grep -c 'inode/directory=ski.desktop' "$HOME/.config/mimeapps.list")" 1
"$t/src/install.sh" --no-packages > /dev/null; check "installing again keeps the new config" "$(grep -c -- '-- monolit$' "$h")" 1
monolit uninstall > /dev/null; check "kitty is let go" "$(grep -c monolit "$HOME/.config/kitty/kitty.conf" 2> /dev/null)" "$(command -v kitty > /dev/null && echo 0)"
check "the config outlives Monolit" "$(grep -c 'SUPER + Return' "$h") $(grep -c -- '-- monolit$' "$h")" "1 0"
rm -rf "$HOME/.config/hypr"; mkdir "$HOME/.config/hypr"; echo 'gaps_in = 5' > "${h%.lua}.conf"
"$t/src/install.sh" --no-packages > /dev/null 2>&1; check "an old hyprland.conf stops the install" "$? $(ls "$HOME/.config/hypr") $(ls -d "$dir" 2>/dev/null)" "1 hyprland.conf "
rm "${h%.lua}.conf"
# The example Hyprland writes by itself, with a line from an earlier install; then the same file with one change in it.
export MONOLIT_EXAMPLE=$t/example.lua; printf -- '-- This is an example Hyprland Lua config file.\nlocal fileManager = "dolphin"\n\nhl.bind("SUPER + E", hl.dsp.exec_cmd(fileManager))\n' > "$MONOLIT_EXAMPLE"
{ echo 'hl.config({ autogenerated = true }) -- remove this line'; echo; cat "$MONOLIT_EXAMPLE"; printf '\ndofile("/old/monolit.lua") -- monolit\n'; } > "$h"; cp "$h" "$t/auto"
"$t/src/install.sh" --no-packages > /dev/null 2>&1
check "Hyprland's example gives way to the new config" "$(grep -c 'SUPER + E", hl.dsp.exec_cmd("ski")' "$h") $(grep -c -- '-- monolit$' "$h") $(cmp "$t/auto" "$h".before-monolit-* && echo kept)" "1 1 kept"
rm "$h".before-monolit-*; sed 's/dolphin/thunar/' "$t/auto" > "$h"; cp "$h" "$t/changed"; "$t/src/install.sh" --no-packages > /dev/null 2>&1
check "a changed example is somebody's config" "$(cmp "$t/changed" "$h" && echo same)" same
rm -rf "$HOME/.config/hypr" "$dir" "$HOME/.local/bin/monolit"; mkdir "$HOME/.config/hypr"; printf '#!/bin/sh\nexit 1\n' > "$t/fake/Hyprland"; chmod +x "$t/fake/Hyprland"
"$t/src/install.sh" --no-packages > /dev/null 2>&1; check "a rejected new config is removed" "$? $(ls "$HOME/.config/hypr")" "1 "
# Made-up hardware: an NVIDIA card, first without and then with its driver. The next device is NVIDIA sound, which does not count.
rm "$t/fake/Hyprland"; mkdir -p "$t/sys/bus/pci/devices/a" "$t/sound/bus/pci/devices/a"
echo 0x10de | tee "$t/sys/bus/pci/devices/a/vendor" > "$t/sound/bus/pci/devices/a/vendor"; echo 0x030000 > "$t/sys/bus/pci/devices/a/class"; echo 0x040300 > "$t/sound/bus/pci/devices/a/class"
nvidia() { MONOLIT_SYS=$1 "$t/src/install.sh" --dry-run --no-packages | grep -c NVIDIA; }
a=$(nvidia "$t/sys"); b=$(nvidia "$t/sound"); mkdir -p "$t/sys/module/nvidia"; check "a note for NVIDIA without its driver" "$a $b $(nvidia "$t/sys")" "1 0 0"
