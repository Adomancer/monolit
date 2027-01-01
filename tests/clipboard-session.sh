# The shell must not wait for a program that holds the clipboard and does not answer. Run: tools/nested.sh tests/clipboard-session.sh OUTPUT_DIR
out=$1; mkdir -p "$out"; m=$PWD/bin/monolit
echo "{\"wallpaper\": \"${WALL:-}\"}" > "$MONOLIT_CONFIG_DIR/config.json"
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"${2:-}\", key = \"$1\" })" > /dev/null; sleep .1; }
opens() { local s; s=$(date +%s%3N); $m panel toggle "$1" > /dev/null; for _ in $(seq 60); do hyprctl layers | grep -q monolit-panel && break; sleep .03; done; s=$(($(date +%s%3N) - s)); [ $s -lt 700 ] && echo quick || echo "$s ms"; }
typed() { key a CTRL; key c CTRL; sleep .2; wl-paste -n; }
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & sleep 3
printf words | wl-copy; sleep .4
check "the launcher opens" "$(opens launcher)" quick; sleep .5; key v CTRL; check "pasting works" "$(typed)" words
key Down; key Tab; key Return CTRL; check "Tab writes nothing" "$(typed)" words
key a CTRL; python3 tests/type.py "one two three four five six seven eight nine ten eleven twelve thirteen"; grim -o "$SCREEN" "$out/long.png"; $m panel close; sleep .6
printf stuck | wl-copy; sleep .4; holder=$(pgrep -n wl-copy); kill -STOP "$holder"; sleep .3
for p in launcher system clipboard; do check "$p opens while the clipboard is stuck" "$(opens $p)" quick; sleep .3; $m panel close; sleep .6; done
kill -CONT "$holder"; kill "$holder"
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg' "$out/shell.log" | sort | uniq -c)" ""
