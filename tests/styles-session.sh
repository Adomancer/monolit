# Switches between the three styles while the shell runs, and clicks through each. Run: tools/nested.sh tests/styles-session.sh OUTPUT_DIR
out=$1; m=$PWD/bin/monolit
corner=$(hyprctl monitors -j | python3 -c 'import json,sys; o=next(m for m in json.load(sys.stdin) if m["name"]=="TEST"); print("%d,%d 10x10" % (o["x"] + 200, o["y"] + 1010))')
echo "{\"wallpaper\": \"$WALL\"}" > "$MONOLIT_CONFIG_DIR/config.json"
python3 tests/fake-apps.py "$WALL" > "$out/fake.log" 2>&1 & fake=$!
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & sleep 1.8
trap 'kill $fake' EXIT
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
click() { python3 tests/pointer.py click "$@"; sleep .4; }
shot() { grim -o "$SCREEN" "$out/$1.png"; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"\", key = \"$1\" })" > /dev/null; sleep .08; }
# The music widget is a dark block in the bottom left corner, over a bright part of the picture.
widget() { grim -g "$1" -t ppm - | python3 -c 'import sys; d=sys.stdin.buffer.read()[-300:]; print("shown" if sum(d)/len(d) < 60 else "hidden")'; }
reserved() { hyprctl monitors -j | python3 -c 'import json,sys; print(next(m["reserved"][1] for m in json.load(sys.stdin) if m["name"]=="TEST"))'; }
# style, bar height, a point on the Silent tile, a point beside the open System panel
while read -r style bar x y; do
    $m style set $style > /dev/null; sleep .4
    check "$style reserves its bar" "$(reserved)" $bar
    check "$style: widgets show on an empty desktop" "$(widget "$corner")" shown
    click 1870 $((bar / 2 + 3)); check "$style: the clock opens Today" "$($m panel active)" today; shot $style-today
    $m panel toggle system > /dev/null; sleep .6
    before=$($m config get notifications.dnd); click $x $y; check "$style: a tile switches" "$([ "$before" != "$($m config get notifications.dnd)" ] && echo yes)" yes
    click 1300 700; check "$style: a click outside closes" "$($m panel active)" ""
    $m panel toggle music > /dev/null; sleep .6; key Tab; shot $style-focus
    $m style next > /dev/null; sleep .5; check "$style: the panel survives a switch" "$($m panel active)" music; shot $style-next; $m panel close; sleep .3
    $m style set $style > /dev/null; sleep .4; $m panel toggle launcher > /dev/null; sleep .5; python3 tests/type.py calculator; sleep .3; launcher=$(widget "$corner"); $m panel close; sleep .4
    [ $style != stones ] || check "stones: widgets under the launcher hide" "$launcher" hidden
    check "$style: widgets are back after the launcher" "$(widget "$corner")" shown
done <<'T'
carved 56 1500 540
slabs 60 1490 600
stones 56 1600 650
T
check "an unknown style is refused" "$($m style set round)" false
check "no QML warnings" "$(grep -vE "INFO|portal|qt.svg.draw" "$out/shell.log" | sort | uniq -c)" ""
