# Windows that change while the overview is open keep their pictures. Run: WALL=picture.jpg tools/nested.sh tests/overview-live-session.sh OUTPUT_DIR
out=$1; cfg=$MONOLIT_CONFIG_DIR; m=$PWD/bin/monolit; mkdir -p "$out"
echo "{\"wallpaper\": \"$WALL\", \"wallpapers\": \"$cfg\"}" > "$cfg/config.json"
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
win() { kitty --title "$1" -o background="$2" sh -c "exec sleep 90" > /dev/null 2>&1 & last=$!; }
# Which of the windows show their own colour, as it is or under the veil of one that is not chosen.
seen() { grim -o "$SCREEN" "$out/$1.png"; python3 - "$out/$1.png" <<'P'
import sys
from PIL import Image
count = {}
for p in Image.open(sys.argv[1]).convert("RGB").crop((0, 100, 1920, 900)).get_flattened_data():
    big = max(p)
    if big > 60 and sorted(p)[1] < big * .4: k = "rgb"[p.index(big)]; count[k] = count.get(k, 0) + 1
print("".join(k for k in "rgb" if count.get(k, 0) > 20000))
P
}
hyprctl eval "hl.config({ animations = { enabled = true } })" > /dev/null
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & sleep 2
win red "#c01010"; sleep .8; win green "#10c010"; sleep .8
$m panel toggle overview > /dev/null; sleep 1.2; check "both windows are seen" "$(seen two)" rg
for i in 1 2 3; do
    win blue "#1010c0"; sleep 2; check "round $i: a new window comes in" "$(seen "more-$i")" rgb
    kill $last; sleep 1.6; check "round $i: and goes again" "$(seen "less-$i")" rg
done
echo "recordings ended by the compositor: $(grep -c 'Ending recording' "$out/shell.log")"
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg|Ending recording' "$out/shell.log" | sort | uniq -c | head -5)" ""
