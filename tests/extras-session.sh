# Notification sound, web search from the launcher and staying awake for media, with stand-ins for the programs they start.
# Run: tools/nested.sh tests/extras-session.sh OUTPUT_DIR
out=$1; m=$PWD/bin/monolit; cfg=$MONOLIT_CONFIG_DIR; mkdir -p "$out" "$cfg/bin"
for p in pw-play xdg-open systemctl; do printf '#!/bin/sh\nprintf "%%s\\n" "$@" >> "%s/%s.log"\n' "$cfg" "$p" > "$cfg/bin/$p"; touch "$cfg/$p.log"; done
chmod +x "$cfg"/bin/*; export PATH="$cfg/bin:$PATH" MONOLIT_TEST_IDLE=1
config() { python3 - "$cfg" "$WALL" "$1" <<'P'
import json, sys
json.dump({"wallpaper": sys.argv[2], "launcher": {"web": "duckduckgo"}, "idle": dict({"lock": 0, "sleep": 0}, **json.loads(sys.argv[3]).get("idle", {})), "notifications": dict({"sound": True, "soundFile": "~/ding.oga"}, **json.loads(sys.argv[3]).get("notifications", {}))}, open(sys.argv[1] + "/config.json", "w"))
P
sleep .7; }
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
played() { wc -l < "$cfg/pw-play.log"; }
screen() { hyprctl monitors -j | python3 -c "import json, sys; print([m['dpmsStatus'] for m in json.load(sys.stdin) if m['name'] == '$SCREEN'][0])"; }
config '{"idle": {"screenOff": 0}}'
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & shell=$!; fake=; trap 'kill $shell $fake' EXIT; sleep 2.5
notify-send one; sleep .4; check "a notification plays the chosen sound" "$(cat "$cfg/pw-play.log")" "$HOME/ding.oga"
config '{"idle": {"screenOff": 0}, "notifications": {"dnd": true}}'; notify-send two; sleep .4; check "silent stays silent" "$(played)" 1
notify-send -u critical three; sleep .4; check "an urgent one still sounds" "$(played)" 2
config '{"idle": {"screenOff": 0}, "notifications": {"sound": false}}'; notify-send four; sleep .4; check "off is off" "$(played)" 2
$m panel toggle launcher > /dev/null; sleep .5; python3 tests/type.py "xyzzy ab/c."; sleep .3; grim -o "$SCREEN" "$out/web.png"
hyprctl dispatch 'hl.dsp.send_shortcut({ mods = "", key = "Return" })' > /dev/null; sleep .5
check "a web search opens in the browser" "$(cat "$cfg/xdg-open.log")" "https://duckduckgo.com/?q=xyzzy%20ab%2Fc."
config '{"idle": {"screenOff": 2}}'; sleep 3; check "the screen goes off when idle" "$(screen)" False
config '{"idle": {"screenOff": 0}}'; check "and on again" "$(screen)" True
python3 tests/fake-apps.py "$WALL" > /dev/null 2>&1 & fake=$!; sleep 1.2
config '{"idle": {"screenOff": 2, "media": true}}'; sleep 3; check "media keeps it on" "$(screen)" True
$m media toggle > /dev/null; sleep 3.4; check "paused media does not" "$(screen)" False
config '{"idle": {"screenOff": 2, "media": false}}'; check "nothing else was started" "$(cat "$cfg/systemctl.log")" ""
w=$(grep -vE 'INFO|portal|qt.svg' "$out/shell.log" | sort | uniq -c); [ -z "$w" ] && echo "ok   no QML warnings" || echo "FAIL warnings: $w"
