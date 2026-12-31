# Drives the bar and OSD in the test session. Run: tools/nested.sh tests/m1-session.sh OUTPUT_DIR
out=$1; m=$PWD/bin/monolit; cfg=$MONOLIT_CONFIG_DIR/config.json
echo "{\"wallpaper\": \"$WALL\"}" > "$cfg"
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & sleep 1.8
[ -z "$(grep -m1 "Failed to load" "$out/shell.log")" ] || { grep -m3 "caused by" "$out/shell.log"; exit 1; }
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
hyprctl monitors | grep -E 'Monitor|reserved'
shot() { grim -o "$SCREEN" "$out/$1.png"; }
kitty --title '~/project' sh -c 'sleep 60' > /dev/null 2>&1 & sleep 1
hyprctl dispatch 'hl.dsp.focus({ workspace = "2" })' > /dev/null; kitty --title 'notes' sh -c 'sleep 60' > /dev/null 2>&1 & sleep 1; shot bar
for k in 3 5; do hyprctl dispatch "hl.dsp.focus({ workspace = \"$k\" })" > /dev/null; sleep .4; shot bar-ws$k; done

quiet=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -c MUTED); vol=$($m volume get); $m volume up; sleep .45; check "volume up" "$($m volume get)" "$(( vol + 5 > 100 ? 100 : vol + 5 ))"; shot osd-volume
$m volume mute; sleep .4; shot osd-muted; $m volume mute; wpctl set-volume @DEFAULT_AUDIO_SINK@ "$vol%"; wpctl set-mute @DEFAULT_AUDIO_SINK@ "$quiet"; sleep .3; check "volume restored" "$($m volume get)" "$vol"
b=$($m brightness get); $m brightness down; sleep .4; check "brightness down" "$($m brightness get)" "$((b - 5))"; shot osd-brightness
brightnessctl -q set "$BRIGHT"; sleep .3; check "brightness change from outside is seen" "$($m brightness get)" "$b"
sleep 1.9; check "OSD window is gone when idle" "$(hyprctl layers | grep -c monolit-osd)" 0

check "bad value refused" "$($m config set bar.workspaces 99)" false
check "good value accepted" "$($m config set bar.workspaces 7)" true; sleep .3
check "written to disk" "$(python3 -c "import json;d=json.load(open('$cfg'));print(d['bar']['workspaces'], 'wallpaper' in d)")" "7 True"
echo '{ broken' > "$cfg"; sleep .4
check "broken file keeps the last values" "$($m config get bar.workspaces)" 7
check "broken file refuses writes" "$($m config set bar.workspaces 3)" false
check "broken file untouched" "$(cat "$cfg")" "{ broken"
echo '{"bar":{"workspaces":5},"accent":"#77ddaa"}' > "$cfg"; sleep .5; check "repaired file applies live" "$($m config get bar.workspaces)" 5
hyprctl dispatch 'hl.dsp.focus({ workspace = "8" })' > /dev/null; sleep .5; shot bar-ws8
$m bar toggle > /dev/null; sleep .5; check "hidden bar frees its space" "$(hyprctl monitors -j | python3 -c 'import json,sys;print(json.load(sys.stdin)[0]["reserved"][1])')" 0; shot bar-hidden; $m bar toggle > /dev/null
check "unknown panel refused" "$($m panel toggle nope)" false
hyprctl output create headless SECOND > /dev/null; sleep .8; check "second monitor gets a bar" "$(hyprctl layers | grep -c monolit-bar)" 2
hyprctl output remove SECOND > /dev/null; sleep .8; check "bar leaves with the monitor" "$(hyprctl layers | grep -c monolit-bar)" 1
pid=$(pgrep -f "qs -p $PWD --no-color" | head -1); sleep 1
echo "idle: $(tools/measure.sh "$pid" 5)"
t0=$(date +%s%3N); for _ in 1 2 3 4 5; do $m volume get > /dev/null; done; echo "ipc call: $(( ($(date +%s%3N) - t0) / 5 )) ms"
check "status while running" "$($m status)" running; [ "$(qs -p /nonexistent ipc show > /dev/null 2>&1; echo $?)" != 0 ] || echo "FAIL status cannot tell a stopped shell"
warnings=$(grep -vE 'INFO|portal|Parse error' "$out/shell.log" | sort | uniq -c)
check "no QML warnings" "$warnings" ""
