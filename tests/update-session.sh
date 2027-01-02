# The update button in the settings window, from an old release to a new one. Run: WALL=picture.jpg NESTED_TIMEOUT=90 tools/nested.sh tests/update-session.sh OUTPUT_DIR
out=$1; mkdir -p "$out"; cfg=$MONOLIT_CONFIG_DIR; src=$cfg/src; export XDG_DATA_HOME=$cfg/data; d=$XDG_DATA_HOME/monolit; m=$d/bin/monolit
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
pid() { qs -p "$d" list 2> /dev/null | sed -n 's/.*Process ID: //p'; }
u() { timeout 5 qs -p "$d" ipc call updates "$@" 2> /dev/null; }
shot() { grim -o "$SCREEN" "$out/$1.png"; }
crashes() { ls ~/.cache/quickshell/crashes 2> /dev/null | wc -l; }
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
mkdir -p "$src" "$cfg/data"; git ls-files -co --exclude-standard | tar -cf - -T - | tar -xf - -C "$src"; g() { git -C "$src" -c init.defaultBranch=main "$@" > /dev/null; }
g init; g add -A; g commit -m one; g tag v1.0.0; git clone -q "$src" "$d"; git -C "$d" checkout -q --detach v1.0.0
echo "{\"wallpaper\": \"$WALL\", \"language\": \"${LANGUAGE_TO_TEST:-en}\"}" > "$cfg/config.json"; was=$(crashes)
hyprctl eval "dofile('$d/hypr/monolit.lua')" > /dev/null; $m start > /dev/null 2>&1; sleep 2.5; one=$(pid)
open() { $m settings toggle; sleep 1.2; python3 tests/pointer.py click 1000 300; hyprctl dispatch 'hl.dsp.send_shortcut({ mods = "CTRL", key = "Prior" })' > /dev/null; sleep .6; }
open; check "nothing newer" "$(u state)" current; shot current; $m settings toggle
echo "// new" >> "$src/shell.qml"; g commit -am two; g tag v1.1.0; mv "$src" "$src.away"
u look; sleep 1; check "no connection" "$(u state)" offline; mv "$src.away" "$src"
u look; sleep 1; check "a newer release is seen" "$(u state)" available
open; shot available; mv "$src" "$src.away"; u install; sleep 1.5; check "a failed update says so and changes nothing" "$(u state) $(git -C "$d" describe --tags) $(pid)" "offline v1.0.0 $one"
shot offline; mv "$src.away" "$src"; u look; sleep 1
python3 tests/pointer.py click 1457 303
sleep 1; for _ in $(seq 30); do [ "$(pid)" ] && [ "$(pid)" != "$one" ] && break; sleep .3; done; sleep 2.5; two=$(pid)
check "the new release runs" "$(git -C "$d" describe --tags) $([ "$two" ] && [ "$two" != "$one" ] && echo restarted)" "v1.1.0 restarted"
check "and says so" "$(grep -c 'Monolit is now v1.1.0\|Monolit sekarang v1.1.0' "$cfg/notifications.json")" 1; shot done
open; check "nothing newer any more" "$(u state)" current
check "nothing crashed" "$(crashes)" "$was"; check "no QML warnings" "$($m log 2> /dev/null | grep -E 'WARN|ERROR' | grep -vE 'portal|qt.svg' | head)" ""
