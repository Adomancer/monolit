# Drives the right panels with real key and pointer events. Run: tools/nested.sh tests/m2-session.sh OUTPUT_DIR
out=$1; m=$PWD/bin/monolit; cfg=$MONOLIT_CONFIG_DIR/config.json
echo "{\"wallpaper\": \"$WALL\", \"weather\": {\"place\": \"Jakarta\"}}" > "$cfg"
python3 tests/fake-apps.py "$WALL" > "$out/fake.log" 2>&1 & fake=$!
MONOLIT_DRY_RUN=1 qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & shell=$!; sleep 1.8
trap 'kill $fake' EXIT
[ -z "$(grep -m1 "Failed to load" "$out/shell.log")" ] || { grep -m3 "caused by" "$out/shell.log"; exit 1; }
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
shot() { grim -o "$SCREEN" "$out/$1.png"; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"\", key = \"$1\" })" > "$out/key.log"; sleep .08; }
for p in system network audio today music power; do $m panel toggle $p > /dev/null; sleep 1.1; shot $p; done
check "one panel window" "$(hyprctl layers | grep -c monolit-panel)" 1
key Escape; sleep .4; cat "$out/key.log"; check "Escape closes" "$($m panel active)" ""; check "closed panel leaves no window" "$(hyprctl layers | grep -c monolit-panel)" 0

notify-send -a Mail "Rina" "Are we still on for 19.00?" -A reply=Reply -A later="Remind me" > "$out/action.log" & sleep .1
notify-send -u critical "Battery low" "Plug in the charger" & notify-send -t 600 Firefox "Download finished: <b>report</b>.pdf"; sleep .5; shot popups
check "three arrived" "$($m notifications count)" 3
for i in 1 2 3; do notify-send "extra $i"; done; sleep .4; shot popups-many
$m panel toggle system > /dev/null; sleep .6; shot system-notes; $m panel close
$m notifications silent > /dev/null; notify-send "quiet one"; sleep .3; check "silent still keeps it" "$($m notifications count)" 7; $m notifications silent > /dev/null
$m notifications clear; sleep .2; check "clear" "$($m notifications count)" 0

$m panel toggle music > /dev/null; sleep .5; for _ in 1 2 3; do key Tab; done; shot music-focus; key Return; sleep .3
check "play/pause by keyboard" "$(grep -cE "^(PlayPause|Pause|Play)$" "$out/fake.log")" 1; $m media next; sleep .2; check "next" "$(grep -c Next "$out/fake.log")" 1
$m panel toggle power > /dev/null; sleep .5; key Tab; key Return; sleep .3; check "Lock from the power panel" "$(grep -c 'session: lock' "$out/shell.log")" 1
$m panel toggle power > /dev/null; sleep .4; for _ in 1 2 3 4 5; do key Tab; done; key Return; sleep .9; check "a short press does not shut down" "$(grep -c 'session: shutdown' "$out/shell.log")" 0; $m panel close; sleep .3

hyprctl dismissnotify > /dev/null
click() { python3 tests/pointer.py click "$@"; }
click 1870 20; sleep .5; check "clicking the clock opens Today" "$($m panel active)" today; shot today-loaded
$m panel toggle system > /dev/null; sleep .5; click 1600 650; check "clicking a tile" "$($m config get notifications.dnd)" true; click 1600 650
b=$($m brightness get); python3 tests/pointer.py drag 1500 432 1668 432; sleep .3; check "dragging the brightness block" "$($m brightness get)" 50; $m config get audio.max > /dev/null; brightnessctl -q set "$BRIGHT"; sleep .2; check "brightness restored" "$($m brightness get)" "$b"
click 600 600; sleep .4; check "a click outside closes the panel" "$($m panel active)" ""
$m panel toggle power > /dev/null; sleep .5; click 1700 1000 272 1.4; sleep .2; check "holding shuts down" "$(grep -c 'session: shutdown' "$out/shell.log")" 1
click 1392 34 273; sleep .4
check "right click opens the tray menu" "$($m panel active)" tray; sleep .3; shot tray; key Tab; key Return; sleep .3; check "menu entry reaches the app" "$(grep -c 'Event 1' "$out/fake.log")" 1
$m config set language id > /dev/null; $m panel toggle today > /dev/null; sleep .6; shot today-id; $m panel close
sleep .5; echo "idle after panels: $(tools/measure.sh $shell 4)"
check "no QML warnings" "$(grep -vE 'INFO|portal' "$out/shell.log" | sort | uniq -c)" ""
