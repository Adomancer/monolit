# The settings window and what its options change, in parts that can run side by side.
# Run: tools/nested.sh tests/settings-session.sh OUTPUT_DIR PART     PART: window, controls, carved, slabs, stones or look
part=$2; out=$1/$part; mkdir -p "$out"; m=$PWD/bin/monolit
echo "{\"wallpaper\": \"$WALL\"}" > "$MONOLIT_CONFIG_DIR/config.json"
hyprctl eval "dofile('$PWD/hypr/monolit.lua')" > /dev/null
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & sleep 2
if grep -m5 "caused by" "$out/shell.log"; then echo "FAIL $part: the shell did not load"; exit 1; fi
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
shot() { grim -o "$SCREEN" "$out/$1.png"; }
set() { $m config set "$1" "$2" > /dev/null; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"${2:-}\", key = \"$1\" })" > /dev/null; sleep .1; }
json() { python3 -c "import json,sys; d=json.load(sys.stdin); print($1)"; }
reserved() { hyprctl monitors -j | json 'next(m["reserved"] for m in d if m["name"]=="TEST")'; }
layer() { hyprctl layers -j | json "next(([l['x']-d['TEST'].get('x',0), l['y'], l['w'], l['h']] for s in d['TEST']['levels'].values() for l in s if l['namespace']=='monolit-$1'), None)"; }
option() { hyprctl getoption "$1" -j | json 'd.get("int", d.get("float", d.get("css", d.get("custom"))))'; }

case $part in
window)
kitty sh -c 'sleep 60' > /dev/null 2>&1 & sleep 1
$m settings toggle; sleep 1; shot settings-look
check "the window floats at its own size" "$(hyprctl clients -j | json 'next([c["floating"], c["size"]] for c in d if c["title"]=="Monolit")')" "[True, [1120, 760]]"
key Down; key Down; shot settings-focus; key Return; sleep .5; shot settings-bar
key f CTRL; python3 tests/type.py corner; sleep .5; shot settings-search; key Escape; sleep .3; key Escape; sleep .5; shot settings-back; check "Escape goes back to the wall first" "$(hyprctl clients -j | grep -c '"title": "Monolit"')" 1; $m settings toggle; sleep .4 ;;
controls)
layout() { $m config get bar.layout; }
bar() { grim -g "$corner 4x4" -t ppm - | python3 -c 'import sys; d=sys.stdin.buffer.read()[-48:]; print("shown" if sum(d)/len(d) < 40 else "hidden")'; }
corner=$(hyprctl monitors -j | json '"%d,%d" % next((m["x"] + 40, m["y"] + 18) for m in d if m["name"]=="TEST")')
$m settings toggle; sleep 1; python3 tests/pointer.py click 728 546; sleep .5
python3 tests/pointer.py drag 1097 509 560 509; sleep .5; shot dragged; check "a part is dragged to the left" "$(layout)" '"launcher workspaces clock | title | tray status"'
key Right; sleep .3; check "an arrow key moves it on" "$(layout)" '"launcher workspaces | title clock | tray status"'
python3 tests/pointer.py click 1098 226; sleep .5; check "the page is reset" "$(layout)" '"launcher workspaces | title | tray status clock"'
python3 tests/pointer.py click 1456 856; sleep .4; check "a switch turns on" "$($m config get bar.autohide)" true; shot switched
python3 tests/pointer.py scroll 900 700 4; sleep .5; shot scrolled; python3 tests/pointer.py drag 1167 782 1260 782; sleep .5; echo "     bar size $($m config get bar.size)"; check "a slider moves" "$([ "$($m config get bar.size)" -gt 100 ] && echo yes)" yes; set bar.size 100; sleep .4
key Page_Up CTRL; sleep .5; before=$($m config get look.scale); shot unscrolled; python3 tests/pointer.py scroll 660 613 3; sleep .6; shot scrolled-over
check "the wheel over a slider changes nothing" "$($m config get look.scale) $($m config get look.roundness) $($m config get look.opacity)" "$before 100 100"
check "but moves the page" "$(python3 -c 'import sys; from PIL import Image, ImageChops; a, b = [Image.open(f"{sys.argv[1]}/{n}.png").convert("RGB").crop((420, 290, 940, 800)) for n in ("unscrolled", "scrolled-over")]; print("moved" if ImageChops.difference(a, b).getbbox() else "still")' "$out")" moved
$m settings toggle; python3 tests/pointer.py scroll 900 600 0; sleep 1.5; check "the bar hides" "$(bar)" hidden
python3 tests/pointer.py scroll 900 1 0; sleep .6; check "the pointer at the edge brings it back" "$(bar)" shown
python3 tests/pointer.py scroll 900 600 0; sleep 1.5; check "and leaving hides it" "$(bar)" hidden ;;
carved|slabs|stones)
style=$part
set style $style; set bar.position bottom; sleep .6
check "$style: the bar reserves the bottom" "$(reserved | json 'd[1]==0 and d[3]>40')" True
$m panel toggle system > /dev/null; sleep .6; shot $style-bottom-panel; $m panel close
set bar.position top; sleep .4; set bar.autohide true; sleep 1.2; check "$style: a hidden bar reserves nothing" "$(reserved)" "[0, 0, 0, 0]"; shot $style-hidden
$m panel toggle today > /dev/null; sleep .6; shot $style-hidden-panel; $m panel close; set bar.autohide false
for place in top bottomLeft; do
    set notifications.position $place; set osd.position $place; notify-send -t 1500 "Place" "$style $place"; sleep .5; shot $style-$place; sleep 1.4
    $m osd caps; sleep .5; shot $style-$place-osd; sleep 1.4
done ;;
look)
set bar.layout '"launcher workspaces clock | volume title | tray status power"'; set bar.marks dots; set clock.format HH:mm:ss; sleep .5; shot parts
set bar.logo false; sleep .4; shot no-logo; set bar.logo true
check "a wrong layout is refused" "$($m config set bar.layout '"clock clock | | "')" false
set look.palette forest; set look.opacity 70; set look.blur true; set look.scale 85; set look.roundness 50; sleep .6; $m panel toggle system > /dev/null; sleep .6; shot look; $m panel close
$m settings toggle; sleep .8; shot look-settings; $m settings toggle
set look.scale 100; set windows.gapsOut 20; set windows.rounding 14; set windows.border 3; sleep .8; shot windows
check "gaps reach Hyprland" "$(option general:border_size) $(option decoration:rounding)" "3 14"
hyprctl reload > /dev/null; sleep .8; check "and survive a reload" "$(option decoration:rounding)" 14 ;;
esac
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg' "$out/shell.log" | sort | uniq -c)" ""
