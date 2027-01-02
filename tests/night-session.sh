# Night light, with a stand-in for hyprsunset. Run: WALL=picture.jpg tools/nested.sh tests/night-session.sh OUTPUT_DIR PART
# PART: hand or turn. The second waits for the next full minute, so it needs NESTED_TIMEOUT=80.
out=$1; part=$2; m=$PWD/bin/monolit; cfg=$MONOLIT_CONFIG_DIR; mkdir -p "$out" "$cfg/bin"; log=$out/shell-$part.log; : > "$log"
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
printf '#!/bin/sh\necho "$*" > "%s/sunset"\nexec sleep 1000\n' "$cfg" > "$cfg/bin/hyprsunset"; real=$(command -v hyprctl)
printf '#!/bin/sh\n[ "$1" != hyprsunset ] || { echo "$*" >> "%s/told"; exit; }\nexec %s "$@"\n' "$cfg" "$real" > "$cfg/bin/hyprctl"; chmod +x "$cfg"/bin/*; export PATH=$cfg/bin:$PATH
echo "{\"wallpaper\": \"$WALL\"}" > "$cfg/config.json"
start() { qs -p "$PWD" --no-color >> "$log" 2>&1 & shell=$!; for _ in $(seq 30); do sleep .1; $m status > /dev/null && break; done; sleep .7; ! grep -m3 "caused by" "$log" || exit 1; }
again() { kill $shell; wait $shell 2> /dev/null; start; }
lit() { echo "$($m night get) $(pgrep -P $shell -fc 'sleep 1000')"; }
set_to() { $m config set "$1" "$2" > /dev/null; sleep .4; }
trap 'kill $shell' EXIT; start; now=$((10#$(date +%H) * 60 + 10#$(date +%M))); near() { echo $(((now + $1 + 1440) % 1440)); }
if [ "$part" = hand ]; then
    check "off at first" "$(lit)" "false 0"
    $m night toggle > /dev/null; sleep .4; check "on by hand" "$(lit)" "true 1"; check "with its temperature" "$(cat "$cfg/sunset")" "-t 4000"
    set_to night.temperature 3000; check "a new temperature reaches the running one" "$(cat "$cfg/told")" "hyprsunset temperature 3000"
    again; check "still on after a restart" "$(lit)" "true 1"; $m night toggle > /dev/null; sleep .4; check "off by hand" "$(lit)" "false 0"
    set_to night.from "$(near -60)"; set_to night.to "$(near 60)"; check "times alone change nothing" "$(lit)" "false 0"
    set_to night.schedule true; check "the schedule turns it on" "$(lit)" "true 1"
    $m night toggle > /dev/null; sleep .4; check "the hand wins" "$(lit)" "false 0"; again; check "also after a restart" "$(lit)" "false 0"
    set_to night.to "$(near 90)"; check "another schedule starts afresh" "$(lit)" "true 1"
    light=$(pgrep -P $shell -f "sleep 1000"); kill -9 $shell; wait $shell 2> /dev/null; sleep .3; check "gone when the shell is killed" "$(ps -p "$light" -o pid=)" ""; start
    pkill -P $shell -f 'sleep 1000'; sleep .5; check "says so when hyprsunset dies" "$(lit)" "false 0"
else
    sleep $((58 - 10#$(date +%S) > 0 ? 0 : 3)); now=$((10#$(date +%H) * 60 + 10#$(date +%M)))
    set_to night.from "$(near 1)"; set_to night.to "$(near 60)"; set_to night.schedule true; check "not yet" "$(lit)" "false 0"
    sleep $((61 - 10#$(date +%S))); sleep .6; check "on by itself at its time" "$(lit)" "true 1"
fi
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg|hyprsunset ended by itself' "$log" | sort | uniq -c)" ""
