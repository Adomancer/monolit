# Notifications that outlive the shell. Run: WALL=picture.jpg tools/nested.sh tests/history-session.sh OUTPUT_DIR
out=$1; cfg=$MONOLIT_CONFIG_DIR; mkdir -p "$out" "$cfg/repo"
# A copy, because the reload below changes a file.
git ls-files -co --exclude-standard | tar -cf - -T - | tar -xf - -C "$cfg/repo"; cd "$cfg/repo" || exit 1; m=$PWD/bin/monolit; file=$MONOLIT_STATE_DIR/notifications.json; mkdir -p "$out"; : > "$out/shell.log"
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
echo "{\"wallpaper\": \"$WALL\", \"notifications\": {\"timeout\": 1000}}" > "$cfg/config.json"
start() { qs -p "$PWD" --no-color >> "$out/shell.log" 2>&1 & shell=$!; for _ in $(seq 30); do sleep .1; $m status > /dev/null && break; done; sleep .7; ! grep -m3 "caused by" "$out/shell.log" || exit 1; }
again() { kill "-$1" $shell; wait $shell 2> /dev/null; start; }
count() { $m notifications count; }
on_disk() { python3 -c 'import json, sys; print(*[e["summary"] for e in json.load(open(sys.argv[1]))["entries"]])' "$file"; }
popup() { hyprctl layers | grep -c monolit-notifications; }
trap 'kill $shell' EXIT; start
notify-send -a Mail one "First body"; notify-send -a Chat -A yes=Answer two "Second body" & sleep .3; notify-send -e passing; notify-send -h boolean:x-monolit-passing:true now; sleep .7
check "written at once, without the passing ones" "$(on_disk)" "two one"
check "only the user can read it" "$(stat -c %a "$file")" 600
again KILL; check "still there after a crash" "$(count)" 2; check "and not shown again" "$(popup)" 0
check "still private after writing again" "$(notify-send three; sleep .7; stat -c %a "$file")" 600; check "new ones come first" "$(on_disk)" "three two one"
sleep 1.2; $m panel toggle system > /dev/null; sleep .7; grim -o "$SCREEN" "$out/panel.png"; $m panel close
again TERM; check "after a normal stop" "$(count)" 3
notify-send -a Mail fresh; sleep .6; loads=$(grep -c "Configuration Loaded" "$out/shell.log"); echo "// changed" >> shell.qml; sleep 2.5
check "the shell reloads" "$(($(grep -c "Configuration Loaded" "$out/shell.log") - loads))" 1; check "which doubles nothing" "$(count)" 4
$m config set notifications.remember false > /dev/null; sleep .7; check "off empties the file" "$(on_disk)" ""; check "but not the list" "$(count)" 4
$m config set notifications.remember true > /dev/null; sleep .7; check "and on again" "$(on_disk)" "fresh three two one"
$m notifications clear; sleep .7; check "clearing clears the file" "$(count) $(on_disk)" "0 "
again TERM; check "and they stay away" "$(count)" 0
kill $shell; wait $shell 2> /dev/null; echo '{ broken' > "$file"; start; notify-send four; sleep .7; check "a broken file is left alone" "$(count) $(cat "$file")" "1 { broken"
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg|notifications.json is broken' "$out/shell.log" | sort | uniq -c)" ""
