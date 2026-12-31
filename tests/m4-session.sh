# Widgets, lyrics and the editor. Run: tools/nested.sh tests/m4-session.sh OUTPUT_DIR
out=$1; m=$PWD/bin/monolit; cfg=$MONOLIT_CONFIG_DIR; mkdir -p "$cfg/lrc"
echo "{\"wallpaper\": \"$WALL\", \"weather\": {\"place\": \"Jakarta\"}, \"lyrics\": {\"folder\": \"$cfg/lrc\", \"online\": false}}" > "$cfg/config.json"
python3 - "$cfg/lrc/Contoh Artis - Tinggal Kita Berdua.lrc" <<'P'
import sys
lines = ["Lampu kota mulai padam", "Tinggal kita berdua di sini", "Menunggu pagi datang lagi"]
f = lambda t: "%02d:%05.2f" % divmod(t, 60)
with open(sys.argv[1], "w") as o:
    for i in range(40):
        t, w = 60 + i * 3, lines[i % 3].split()
        o.write(f"[{f(t)}]" + " ".join(f"<{f(t + k * .6)}>{x}" for k, x in enumerate(w)) + "\n")
P
node --input-type=module -e 'import * as L from "./logic/layout.mjs"; console.log(L.serialize({ desktop: L.preset("lyric"), lock: L.defaults().lock }))' > "$cfg/layout.json"; before=$(md5sum < "$cfg/layout.json")
python3 tests/fake-apps.py "$WALL" > "$out/fake.log" 2>&1 & fake=$!
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & shell=$!; trap 'kill $fake' EXIT; sleep 2.6
[ -z "$(grep -m1 "Failed to load" "$out/shell.log")" ] || { grep -m3 "caused by" "$out/shell.log"; exit 1; }
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
shot() { grim -o "$SCREEN" "$out/$1.png"; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"${2:-}\", key = \"$1\" })" > /dev/null; sleep .1; }
count() { python3 -c "import json; print(len(json.load(open('$cfg/layout.json'))['$1']))"; }
check "lyrics found" "$($m lyrics state | cut -d' ' -f1)" found; shot lyrics
echo "lyrics playing: $(tools/measure.sh $shell 3)"
$m panel toggle music > /dev/null; sleep .6; shot music; $m panel close; sleep .3
$m editor open desktop > /dev/null; sleep .8; shot editor
python3 tests/pointer.py click 400 900; shot editor-selected; python3 tests/pointer.py drag 400 900 800 600 & drag=$!; sleep .62; shot editor-drag; wait $drag; sleep .4
key Down SHIFT; key Tab; key d CTRL; sleep .2; shot editor-dup; key z CTRL; key Escape; key Escape; sleep .3
check "cancel writes nothing" "$(md5sum < "$cfg/layout.json")" "$before"
$m editor open desktop > /dev/null; sleep .5; key Tab; key Delete; key Return; sleep .3; check "delete and save" "$(count desktop)" 1
$m editor open lock > /dev/null; sleep .6; shot editor-lock; for _ in 1 2 3 4 5; do key Tab; key Delete; done; key Return; sleep .3; check "password field stays" "$(python3 -c "import json; print([w['type'] for w in json.load(open('$cfg/layout.json'))['lock']])")" "['password']"
python3 - "$cfg/layout.json" <<'P'
import json, sys
T = {"clock": ["date", "time", "status"], "date": ["lines"], "weather": ["block"], "calendar": ["block"], "battery": ["block"], "system": ["rows"], "music": ["strip", "cover"], "visualizer": ["bars", "steps"], "note": ["block", "paper"], "picture": ["fill", "whole"], "lyrics": ["strip", "stack"]}
S = {"calendar": (8, 8), "music": (10, 2), "lyrics": (11, 4)}
out, x, y, row = [], 0, 1, 0
for t, styles in T.items():
    for s in styles:
        w, h = S.get(t, (7, 4))
        if s == "cover": w, h = 7, 6
        if x + w > 48: x, y, row = 0, y + row, 0
        out.append(dict(id=f"{t}{s}", type=t, style=s, anchor="top-left", x=x, y=y, w=w, h=h, options={"text": "Buy strings for the guitar", "path": sys.argv[1] and __import__("os").environ["WALL"]}))
        x += w; row = max(row, h)
json.dump({"version": 1, "desktop": out, "lock": []}, open(sys.argv[1], "w"))
P
sleep 3.5; shot all; $m wallpaper set "$BRIGHTWALL"; sleep 1.2; shot all-bright
echo "every widget: $(tools/measure.sh $shell 3)"; $m media toggle; sleep .5; echo "paused: $(tools/measure.sh $shell 3)"
echo '{ broken' > "$cfg/layout.json"; sleep .4; $m editor open desktop > /dev/null; sleep .4; key Return; sleep .3; check "a broken layout file is left alone" "$(cat "$cfg/layout.json")" "{ broken"
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg|layout.json is broken' "$out/shell.log" | sort | uniq -c)" ""
