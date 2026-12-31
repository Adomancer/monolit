# Launcher, clipboard and wallpaper. Run: tools/nested.sh tests/m3-session.sh OUTPUT_DIR
out=$1; m=$PWD/bin/monolit; cfg=$MONOLIT_CONFIG_DIR/config.json
echo "{\"wallpaper\": \"$WALL\"}" > "$cfg"
MONOLIT_DRY_RUN=1 qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & shell=$!; sleep 1.8
[ -z "$(grep -m1 "Failed to load" "$out/shell.log")" ] || { grep -m3 "caused by" "$out/shell.log"; exit 1; }
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
shot() { grim -o "$SCREEN" "$out/$1.png"; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"${2:-}\", key = \"$1\" })" > /dev/null; sleep .08; }
windows() { hyprctl clients -j | python3 -c 'import json,sys; print(" ".join(sorted(c["class"] for c in json.load(sys.stdin))))'; }
shot desktop
$m panel toggle launcher > /dev/null; sleep .5; shot launcher; python3 tests/type.py kit; shot launcher-kit; key Return; sleep 1.2
check "typing and Enter starts the app" "$(windows)" kitty; check "launcher closed itself" "$($m panel active)" ""
check "start was counted" "$(cat "$MONOLIT_STATE_DIR/launches.json")" '{"kitty":1}'
$m panel toggle launcher > /dev/null; sleep .4; python3 tests/type.py "99-62"; shot launcher-sum; key Return; sleep .4; check "sum copied" "$(wl-paste -n)" 37
$m panel toggle launcher > /dev/null; sleep .4; python3 tests/type.py "lock"; key Return; sleep .3; check "action runs" "$(grep -c 'session: lock' "$out/shell.log")" 1
$m panel toggle launcher > /dev/null; sleep .4; python3 tests/type.py "calendar and"; key Return; sleep .5; check "action opens a panel on the other side" "$($m panel active)" today; $m panel close; sleep .3

wl-copy "first line"; sleep .25; wl-copy "a longer note that was copied from somewhere and runs over more than one line in the list"; sleep .25; convert -size 320x200 gradient:red-blue "$out/clip.png" 2>/dev/null; wl-copy < "$out/clip.png"; sleep .3
$m panel toggle clipboard > /dev/null; sleep .7; shot clipboard; key Down; key Down; key Return; sleep .4; check "choosing copies" "$(wl-paste -n)" "first line"
$m panel toggle clipboard > /dev/null; sleep .5; n=$(cliphist list | wc -l); key Delete SHIFT; sleep .3; check "Shift+Delete removes one" "$(cliphist list | wc -l)" $((n - 1)); key Escape; sleep .3
check "clip cache is private" "$(stat -c %a "$XDG_RUNTIME_DIR"/monolit-clips/* | sort -u)" 600

shot before; $m panel toggle wallpaper > /dev/null; sleep .8; shot wallpaper; key Right; key Right; sleep .9; shot wallpaper-preview; key Escape; sleep .8; shot wallpaper-back
check "Esc keeps the old one" "$($m wallpaper get)" "$WALL"; check "and restores the picture" "$(python3 -c "
from PIL import Image, ImageChops
a, b = (Image.open('$out/%s.png' % n).convert('RGB').crop((0, 60, 1920, 1080)) for n in ('before', 'wallpaper-back'))
box = ImageChops.difference(a, b).getbbox()  # a blinking terminal cursor is fine
print(None if not box or (box[2] - box[0]) * (box[3] - box[1]) < 100 else box)")" None
$m panel toggle wallpaper > /dev/null; sleep .6; key Right; sleep .1; key Return; sleep .8; [ "$($m wallpaper get)" != "$WALL" ] && echo "ok   Enter keeps the new one" || echo "FAIL Enter"; shot wallpaper-new
$m wallpaper random > /dev/null; sleep 1.5
echo "idle: $(tools/measure.sh $shell 4)"
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg' "$out/shell.log" | sort | uniq -c)" ""
