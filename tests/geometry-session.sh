# Every surface in one style, checked for overlapping text, text outside its shape and corners that do not fit.
# Run: tools/nested.sh tests/geometry-session.sh OUTPUT_DIR STYLE PART [SCALE] [LANGUAGE]     PART: panels, launcher or windows
style=$2; part=$3; scale=${4:-100}; lang=${5:-en}; out=$1/geometry-$style-$scale-$lang; mkdir -p "$out"; m=$PWD/bin/monolit
python3 - "$MONOLIT_CONFIG_DIR" "$style" "$scale" "$lang" <<'P'
import json, os, sys
d, style, scale, lang = sys.argv[1:]
json.dump({"wallpaper": os.environ["WALL"], "style": style, "look": {"scale": int(scale)}, "language": lang, "weather": {"place": "Jakarta"}, "lyrics": {"folder": d + "/lrc", "online": False}}, open(d + "/config.json", "w"))
os.makedirs(d + "/lrc")
with open(d + "/lrc/Contoh Artis - Tinggal Kita Berdua.lrc", "w") as o:
    for i in range(60): o.write("[%02d:%05.2f]%s\n" % (*divmod(60 + i * 3, 60), ["Lampu kota mulai padam", "Tinggal kita berdua di sini", "Menunggu"][i % 3]))
P
python3 tests/fake-apps.py "$WALL" > "$out/fake-$part.log" 2>&1 & fake=$!; trap 'kill $fake' EXIT
qs -p "$PWD" --no-color > "$out/shell-$part.log" 2>&1 & sleep 3.2
if grep -m5 "caused by" "$out/shell-$part.log"; then echo "FAIL $style: the shell did not load"; exit 1; fi
bad=0
look() { grim -o "$SCREEN" "$out/$1.png"; r=$(qs -p "$PWD" ipc call geometry report 2>&1 | head -40); [ -z "$r" ] || { echo "$r" | sed "s/^/FAIL $style $scale $lang $1 -> /"; bad=1; }; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"${2:-}\", key = \"$1\" })" > /dev/null; }
case $part in
panels)
look desktop
for p in system network audio today music power wellbeing clipboard wallpaper; do $m panel toggle $p > /dev/null; sleep .7; look $p; $m panel close > /dev/null; sleep .3; done ;;
launcher)
for q in "" kit xyzzy "99-62"; do $m panel toggle launcher > /dev/null; sleep .5; [ -z "$q" ] || python3 tests/type.py "$q"; sleep .25; look "launcher-$q"; $m panel close > /dev/null; sleep .3; done
notify-send -a Mail "A" "Short"; notify-send -a Messenger -A "yes=Answer" -A "no=Later" -i "$WALL" "A much longer title than fits into a single line of a notification" "And a body that runs over several lines, so that wrapping and the buttons below it both get their turn." & sleep .7; look notifications
$m osd caps > /dev/null; sleep .5; look osd
$m editor open desktop > /dev/null; sleep .7; look editor; key Tab; sleep .3; look editor-chosen
$m editor open lock > /dev/null; sleep .6; look editor-lock ;;
windows)
hyprctl eval "dofile('$PWD/hypr/monolit.lua')" > /dev/null; $m settings toggle > /dev/null; sleep .9
for p in look bar desktop displays windows launcher notifications sound idle wellbeing capture other; do look settings-$p; key Page_Down CTRL; sleep .35; done ;;
esac
[ $bad = 1 ] || echo "ok   $style $part $scale $lang: everything lies where it should"
w=$(grep -vE 'INFO|portal|qt.svg' "$out/shell-$part.log" | sort | uniq -c); [ -z "$w" ] && echo "ok   no QML warnings" || echo "FAIL warnings: $w"
