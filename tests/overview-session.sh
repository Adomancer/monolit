# Workspaces as pillars, and the wallpapers as a spectrum. Run: WALL=picture.jpg tools/nested.sh tests/overview-session.sh OUTPUT_DIR [STYLE] [MODE]
out=$1; cfg=$MONOLIT_CONFIG_DIR; m=$PWD/bin/monolit; mkdir -p "$out"
echo "{\"wallpaper\": \"$WALL\", \"wallpapers\": \"${WALLS:-$(dirname "$WALL")}\", \"style\": \"${2:-stones}\", \"look\": {\"mode\": \"${3:-dark}\"}}" > "$cfg/config.json"
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
shot() { grim -o "$SCREEN" "$out/$1.png"; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"${2:-}\", key = \"$1\" })" > /dev/null; sleep "${3:-.15}"; }
report() { check "$1 lies right" "$(qs -p "$PWD" ipc call geometry report)" ""; }
on() { hyprctl clients -j | python3 -c "import json,sys; print(next((c['workspace']['id'] for c in json.load(sys.stdin) if c['title'] == '$1'), 'gone'))"; }
at() { hyprctl activeworkspace -j | python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])'; }
front() { hyprctl activewindow -j | python3 -c 'import json,sys; print(json.load(sys.stdin).get("title", ""))'; }
go() { hyprctl dispatch "hl.dsp.focus({ workspace = \"$1\" })" > /dev/null; sleep .2; }
win() { kitty --title "$1" -o background="$2" -o font_size=28 sh -c "echo; echo '  $1'; ls --color=always /usr; exec sleep 90" > /dev/null 2>&1 & sleep .7; }
hyprctl eval "dofile('$PWD/hypr/monolit.lua')" > /dev/null
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & shell=$!; sleep 2
! grep -m5 "caused by" "$out/shell.log" || exit 1
go 1; win one "#20304a"; win two "#402030"; win three "#204030"; go 3; win four "#3a3a20"; go 4; win five "#303030"; win six "#402a50"; go 1
$m panel toggle overview > /dev/null; sleep .12; shot overview-opening; sleep .9; shot overview; report "the overview"
key Right; key Right "" .7; shot overview-other; report "another pillar"
key Left "" .6; shot overview-empty; key Right "" .5
key Right SHIFT .8; check "Shift and an arrow move a window" "$(on four)" 4; shot overview-moved; report "after moving"
key Return "" .7; check "Enter goes there" "$(at) $(front)" "4 four"; check "and it is closed" "$($m panel active)" ""
$m panel toggle overview > /dev/null; sleep .8; key Left; key Left; key Escape "" .6; check "Escape stays where we were" "$(at)" 4
$m panel toggle overview > /dev/null; sleep .8; key 1 "" .7; check "a digit goes there" "$(at)" 1
# A click on a closed pillar, a stone carried to another one.
$m panel toggle overview > /dev/null; sleep .9; python3 tests/pointer.py click 1585 1000; sleep .8; check "a click goes there" "$(at)" 3
$m panel toggle overview > /dev/null; sleep .9; python3 tests/pointer.py drag 64 700 210 700 1.2 & sleep 1; shot overview-drag; wait $!; sleep .8; shot overview-dropped; check "a stone can be carried over" "$(on one) $(on three) $(on two)" "1 1 2"
key Escape "" .5
# The spectrum.
for _ in $(seq 60); do sleep .5; [ ! -s "$cfg/cache/tones.json" ] || break; done
$m panel toggle wallpaper > /dev/null; sleep 1.2; shot spectrum; report "the spectrum"
for x in 480 500 520; do python3 tests/pointer.py move $x 900; done; sleep 1.2; shot spectrum-pointer; check "the pointer chooses" "$(python3 -c "from PIL import Image, ImageChops; a, b = (Image.open('$out/%s.png' % n).convert('RGB').crop((0, 100, 1920, 600)) for n in ('spectrum', 'spectrum-pointer')); print(bool(ImageChops.difference(a, b).getbbox()))")" True; key Escape "" .6; check "Escape keeps the picture" "$($m wallpaper get)" "$WALL"
$m panel toggle wallpaper > /dev/null; sleep .8; key End; key Left "" .9; shot spectrum-end; report "its end"; key Return "" .6; check "Enter keeps the new one" "$([ "$($m wallpaper get)" != "$WALL" ] && echo yes)" yes
echo "idle: $(tools/measure.sh $shell 3)"
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg' "$out/shell.log" | sort | uniq -c | head -5)" ""
