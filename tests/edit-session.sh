# Drawing on screenshots, with a stand-in for Satty. Run: WALL=picture.jpg tools/nested.sh tests/edit-session.sh OUTPUT_DIR
out=$1; m=$PWD/bin/monolit; cfg=$MONOLIT_CONFIG_DIR; shots=$cfg/shots; mkdir -p "$out" "$cfg/bin"; : > "$out/shell.log"
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
echo "{\"wallpaper\": \"$WALL\", \"capture\": {\"folder\": \"$shots\"}, \"notifications\": {\"timeout\": 20000}}" > "$cfg/config.json"
printf '#!/bin/sh\nprintf "%%s\\n" "$@" > "%s/satty.log"\n' "$cfg" > "$cfg/bin/satty"; chmod +x "$cfg/bin/satty"; export PATH=$cfg/bin:$PATH
start() { qs -p "$PWD" --no-color >> "$out/shell.log" 2>&1 & shell=$!; for _ in $(seq 30); do sleep .1; $m status > /dev/null && break; done; sleep .8; ! grep -m3 "caused by" "$out/shell.log" || exit 1; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"\", key = \"$1\" })" > /dev/null; sleep .1; }
opened() { cat "$cfg/satty.log" 2> /dev/null | tr '\n' ' '; rm -f "$cfg/satty.log"; }
args() { echo "--filename=$1 --output-filename=${1%.png}-edited.png --copy-command=wl-copy "; }
newest() { ls "$shots"/*.png | tail -1; }
trap 'kill $shell' EXIT; start
$m capture edit > /dev/null; sleep .9; grim -o "$SCREEN" "$out/choose.png"; key Return; sleep 1.2
check "straight into the editor" "$(opened)" "$(args "$(newest)")"; check "without a notification" "$($m notifications count)" 0; check "the picture is there" "$(ls "$shots" | wc -l)" 1
sleep 1; $m capture picture > /dev/null; sleep .9; key Return; sleep 1.5; grim -o "$SCREEN" "$out/popup.png"
check "a plain one opens nothing" "$(opened)" ""; check "but says so" "$($m notifications count)" 1; check "its Edit is kept" "$(grep -c '"edit":"/' "$MONOLIT_STATE_DIR/notifications.json")" 1
# The button, found by its place in the popup: left, below the two lines of text.
press() { python3 tests/pointer.py click $1 $2; sleep .9; }
press 1534 182; check "Edit opens it" "$(opened)" "$(args "$(newest)")"; check "and the notification goes" "$($m notifications count)" 0
sleep 1; $m capture picture > /dev/null; sleep .9; key Return; sleep 1.2; kill $shell; wait $shell 2> /dev/null; start
cp "$MONOLIT_STATE_DIR/notifications.json" "$out/"; $m panel toggle system > /dev/null; sleep .8; grim -o "$SCREEN" "$out/stored.png"; press 1534 922; check "also after a restart" "$(opened)" "$(args "$(newest)")"
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg' "$out/shell.log" | sort | uniq -c)" ""
