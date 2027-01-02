# Every surface in one style, checked for overlapping text, text outside its shape and corners that do not fit.
# Run: tools/nested.sh tests/geometry-session.sh OUTPUT_DIR STYLE PART [SCALE] [LANGUAGE]     PART: panels, launcher, windows, widgets, texts or lock
# MORE='{"bar": {"position": "bottom"}}' adds to the config, SIZE=1366x768 changes the screen, TAG names the folder.
style=$2; part=$3; scale=${4:-100}; lang=${5:-en}; out=$1/geometry-$style-$scale-$lang${TAG:+-$TAG}; [ $part != texts ] || out=$out-texts; mkdir -p "$out"; m=$PWD/bin/monolit
python3 - "$MONOLIT_CONFIG_DIR" "$style" "$scale" "$lang" <<'P'
import json, os, sys
d, style, scale, lang = sys.argv[1:]
config = {"wallpaper": os.environ["WALL"], "style": style, "look": {"scale": int(scale)}, "language": lang, "weather": {"place": "Jakarta"}, "lyrics": {"folder": d + "/lrc", "online": False}}
def merge(a, b):
    for k, v in b.items(): a[k] = merge(a.get(k, {}), v) if isinstance(v, dict) else v
    return a
json.dump(merge(config, json.loads(os.environ.get("MORE") or "{}")), open(d + "/config.json", "w"))
os.makedirs(d + "/lrc")
with open(d + "/lrc/Contoh Artis - Tinggal Kita Berdua.lrc", "w") as o:
    for i in range(60): o.write("[%02d:%05.2f]%s\n" % (*divmod(60 + i * 3, 60), ["Lampu kota mulai padam", "Tinggal kita berdua di sini", "Menunggu"][i % 3]))
P
[ -z "${SIZE:-}" ] || { hyprctl eval "hl.monitor({ output = '$SCREEN', mode = '$SIZE@60', position = 'auto', scale = 1 })" > /dev/null; sleep .3; }
long="An app, song or city with a name that never seems to come to an end, however wide the row is"
if [ $part = texts ]; then
    export TITLE=$long ARTIST=$long XDG_DATA_HOME=$MONOLIT_CONFIG_DIR/data; mkdir -p "$XDG_DATA_HOME/applications"
    for n in "Q" "Qqq $long"; do printf '[Desktop Entry]\nType=Application\nName=%s\nGenericName=%s\nIcon=kitty\nExec=true\n' "$n" "$long" > "$XDG_DATA_HOME/applications/q${#n}.desktop"; done
fi
python3 tests/fake-apps.py "$WALL" > "$out/fake-$part.log" 2>&1 & fake=$!; trap 'kill $fake' EXIT
[ $part != windows ] || hyprctl eval "dofile('$PWD/hypr/monolit.lua')" > /dev/null   # as at login: before the shell
qs -p "$PWD" --no-color > "$out/shell-$part.log" 2>&1 & sleep 3.2
if grep -m5 "caused by" "$out/shell-$part.log"; then echo "FAIL $style: the shell did not load"; exit 1; fi
bad=0
# Carved, the bar is one mass from side to side: no wallpaper may show through it.
whole() { [ "$style" != carved ] || python3 - "$1" "$MONOLIT_CONFIG_DIR/config.json" <<'P' || { echo "FAIL carved: a hole in the bar in $1"; bad=1; }
import json, sys
from PIL import Image
i = Image.open(sys.argv[1]).convert("RGB"); w, h = i.size
c = json.load(open(sys.argv[2])); low = c.get("bar", {}).get("position") == "bottom"; light = c.get("look", {}).get("mode") == "light"
hole = lambda p: min(p) < 215 if light else max(p) > 40
sys.exit(sum(hole(i.getpixel((x, h - 3 if low else 2))) for x in range(0, w, 4)) > 3)
P
}
look() { grim -o "$SCREEN" "$out/$1.png"; case $1 in editor*) ;; *) whole "$out/$1.png" ;; esac; r=$(qs -p "$PWD" ipc call geometry report 2>&1 | head -40); [ -z "$r" ] || { echo "$r" | sed "s/^/FAIL $style $scale $lang $1 -> /"; bad=1; }; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"${2:-}\", key = \"$1\" })" > /dev/null; }
case $part in
panels)
look desktop
for p in system network audio today music power wellbeing clipboard wallpaper; do $m panel toggle $p > /dev/null; sleep .7; look $p; $m panel close > /dev/null; sleep .3; done ;;
launcher)
hyprctl eval 'dofile("'$PWD'/hypr/monolit.lua") hl.bind("SUPER + T", hl.dsp.exec_cmd("true"), { description = "A program of your own with a rather long name for one row" }) for i = 1, 9 do hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i })) end' > /dev/null
for q in "" volume xyzzy; do $m panel toggle keys > /dev/null; sleep .6; [ -z "$q" ] || python3 tests/type.py "$q"; sleep .25; look "keys-$q"; [ -n "$q" ] || { key Page_Down; key Page_Down; sleep .3; look keys-end; }; $m panel close > /dev/null; sleep .3; done
for q in "" kit xyzzy "99-62"; do $m panel toggle launcher > /dev/null; sleep .5; [ -z "$q" ] || python3 tests/type.py "$q"; sleep .25; look "launcher-$q"; $m panel close > /dev/null; sleep .3; done
notify-send -a Mail "A" "Short"; notify-send -a Messenger -A "yes=Answer" -A "no=Later" -i "$WALL" "A much longer title than fits into a single line of a notification" "And a body that runs over several lines, so that wrapping and the buttons below it both get their turn." & sleep .7; look notifications
$m osd caps > /dev/null; sleep .5; look osd
$m editor open desktop > /dev/null; sleep .7; look editor; key Tab; sleep .3; look editor-chosen
$m editor open lock > /dev/null; sleep .6; look editor-lock ;;
windows)
$m settings toggle > /dev/null; sleep .9
want=$(python3 -c "import json; print(round(32 * min(100, json.load(open('$MONOLIT_CONFIG_DIR/config.json'))['look'].get('roundness', 100)) / 100))")
got=$(hyprctl getprop class:org.quickshell rounding 2>&1 | grep -oE '[0-9]+' | tail -1); [ "$got" = "$want" ] || { echo "FAIL $style the settings window is rounded by $got, wants $want"; bad=1; }
for p in wall look bar desktop displays windows launcher notifications sound idle wellbeing capture other updates; do look settings-$p; key Page_Down CTRL; sleep .35; done ;;
widgets)
for size in min size max; do
    pages=$(LOOK=$scale SIZE_NAME=$size PICTURE=$WALL node --input-type=module - "$MONOLIT_CONFIG_DIR" <<'N'
// Every widget in every style, as many to a page as fit.
import fs from "node:fs";
import * as L from "./logic/layout.mjs";
const [cols, rows] = [46, 24].map(n => Math.floor(n * 100 / Math.max(100, process.env.LOOK))), pages = [[]];     // cells grow with the size
let x = 0, y = 0, high = 0, n = 0;
for (const type of Object.keys(L.TYPES).filter(t => t !== "password")) for (const style of L.TYPES[type].styles) {
    const [w, h] = L.TYPES[type][process.env.SIZE_NAME];
    if (x + w > cols) { x = 0; y += high; high = 0; }
    if (y + h > rows) { pages.push([]); x = y = high = 0; }
    pages[pages.length - 1].push({ id: `w${++n}`, type, style, anchor: "top-left", x, y, w, h, options: { text: "Buy strings for the guitar, and do not forget the spare set for Friday", path: process.env.PICTURE } });
    x += w; high = Math.max(high, h);
}
pages.forEach((p, i) => fs.writeFileSync(`${process.argv[2]}/page-${i}.json`, L.serialize({ desktop: p, lock: L.defaults().lock })));
console.log(pages.length);
N
)
    for i in $(seq 0 $((pages - 1))); do cp "$MONOLIT_CONFIG_DIR/page-$i.json" "$MONOLIT_CONFIG_DIR/layout.json"; sleep 1.1; look "widgets-$size-$i"; done
done ;;
texts)
look desktop; for p in music today audio; do $m panel toggle $p > /dev/null; sleep .7; look $p; $m panel close > /dev/null; sleep .3; done
$m panel toggle launcher > /dev/null; sleep .5; python3 tests/type.py q; sleep .3; look launcher-q; $m panel close > /dev/null; sleep .3
notify-send "$long" "$long $long $long"; notify-send -a "$long" "x" "y"; notify-send -A "a=$long" -A "b=B" -A "c=$long" "Three buttons" "" & sleep .7; look notifications; $m panel toggle system > /dev/null; sleep .7; look system; $m panel close > /dev/null; sleep .3
$m media toggle > /dev/null; kitty --title "$long" sh -c 'sleep 20' > /dev/null 2>&1 & sleep 1.2; look window-title ;;
lock)
# A copy with a stand-in PAM rule, as in m5: the real password is never involved.
copy=$MONOLIT_CONFIG_DIR/repo; mkdir -p "$copy/pam"; cp -r bin components i18n logic services surfaces theme widgets assets lock.qml shell.qml "$copy"
printf '#!/bin/sh\nread -r p; [ "$p" = abc ]\n' > "$copy/pam/check"; chmod +x "$copy/pam/check"
printf 'auth required pam_exec.so expose_authtok quiet %s/pam/check\naccount required pam_permit.so\n' "$copy" > "$copy/pam/test"
sed -i "s|config: \"login\"|configDirectory: \"$copy/pam\"; config: \"test\"|" "$copy/lock.qml"; sed -i 's/"\$root\/lock.qml" --no-color/"$root\/lock.qml" --no-color > "$MONOLIT_CONFIG_DIR\/lock.log" 2>\&1/' "$copy/bin/monolit"
"$copy/bin/monolit" lock --wait; sleep 1.6; grim -o "$SCREEN" "$out/lock.png"
g=$(grep -o "geometry:.*" "$MONOLIT_CONFIG_DIR/lock.log"); [ "$g" = "geometry: ok" ] || { echo "FAIL $style $scale $lang lock -> ${g:-no report}"; bad=1; }
for _ in $(seq 60); do key a; done; sleep .3; grim -o "$SCREEN" "$out/lock-long.png"; key Escape; for k in a b c; do key $k; sleep .06; done; key Return; sleep 1.2; [ "$(hyprctl locked)" = false ] || { echo "FAIL $style: still locked"; bad=1; } ;;
esac
[ $bad = 1 ] || echo "ok   $style $part $scale $lang: everything lies where it should"
w=$(grep -vE 'INFO|portal|qt.svg' "$out/shell-$part.log" | sort | uniq -c); [ -z "$w" ] && echo "ok   no QML warnings" || echo "FAIL warnings: $w"
