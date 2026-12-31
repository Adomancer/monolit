# Lyrics as they arrive from the internet, with a stand-in for curl. Run: tools/nested.sh tests/lyrics-session.sh OUTPUT_DIR PART
# PART find: titles, word times from another recording, Latin letters, cache, shifting. looks: pictures of every style.
# The looks are pictures to be looked at.
out=$1; part=$2; mkdir -p "$out"; m=$PWD/bin/monolit; cfg=$MONOLIT_CONFIG_DIR; mkdir -p "$cfg/bin" "$cfg/lrc"
cache=${MONOLIT_CACHE_DIR:?run this through tools/nested.sh}; export MONOLIT_NET=$cfg/net PATH="$cfg/bin:$PATH"; mkdir -p "$MONOLIT_NET"
cat > "$cfg/bin/curl" <<'P'
#!/usr/bin/env python3
# lrclib has the lines of the video; NetEase has the words, 20 seconds earlier, as on the album.
import json, os, sys
a = " ".join(sys.argv[1:]); print(a, file=open(os.environ["MONOLIT_NET"] + "/asked", "a"))
if os.path.exists(os.environ["MONOLIT_NET"] + "/down"): sys.exit(6)
JA = ["僕は東京へ行く", "空が青い", "Baby 君だけ", "夜に駆ける"]
lines = [(60 + i * 3, JA[i % 4]) for i in range(45)]
stamp = lambda t: "[%02d:%05.2f]" % divmod(t, 60)
if "lrclib" in a:
    hit = "track_name=夜の歌" in a and "artist_name=Contoh" in a
    print(json.dumps([{"id": 1, "trackName": "夜の歌", "artistName": "Contoh", "duration": 214, "syncedLyrics": "\n".join(stamp(t) + x for t, x in lines)}] if hit else []))
elif "cloudsearch" in a: print(json.dumps({"result": {"songs": [{"id": 7, "name": "夜の歌", "dt": 190000, "ar": [{"name": "Contoh"}]}]}}))
else:
    yrc = []
    for t, x in lines:
        t = (t - 20) * 1000; d = 2400 // len(x)
        yrc.append(f"[{t},2400]" + "".join(f"({t + i * d},{d},0){c}" for i, c in enumerate(x)))
    print(json.dumps({"yrc": {"lyric": "\n".join(yrc)}}))
P
chmod +x "$cfg/bin/curl"
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
shot() { grim -o "$SCREEN" "$out/$1.png"; }
start() { qs -p "$PWD" --no-color >> "$out/shell-$part.log" 2>&1 & shell=$!; sleep "${1:-4}"; if grep -m5 "caused by" "$out/shell-$part.log"; then echo "FAIL the shell did not load"; exit 1; fi; }
layout() { node --input-type=module -e 'import * as L from "./logic/layout.mjs"; const w = JSON.parse(process.argv[1]).map((v, i) => Object.assign({ id: "w" + i, type: "lyrics", anchor: "top-left", x: 0, y: 0, w: 16, h: 5, options: {} }, v)); console.log(L.serialize({ desktop: w, lock: L.defaults().lock }))' "$1" > "$cfg/layout.json"; }
echo "{\"wallpaper\": \"$WALL\", \"style\": \"stones\"}" > "$cfg/config.json"; : > "$out/shell-$part.log"
if [ "$part" = find ]; then
    layout '[{"style": "list", "h": 7}]'
    TITLE="Contoh - 夜の歌 (Official Music Video)" ARTIST="Some Channel" python3 tests/fake-apps.py "$WALL" > /dev/null 2>&1 & fake=$!; trap 'kill $fake' EXIT; sleep .5; start 5
    entry() { python3 -c "import glob, json; d = json.load(open(glob.glob('$cache/lyrics/*.json')[0])); print($1)"; }
    check "found behind the title of a video" "$($m lyrics state | cut -d' ' -f1)" found
    check "with words moved to this recording" "$(entry '[d["words"], d["lines"][0]["time"], round(d["lines"][0]["words"][0]["time"], 1)]')" "[True, 60, 60]"
    check "written in Latin letters" "$(entry 'd["roman"]["夜に駆ける"][0][0]')" yoru
    $m lyrics line | grep -qE '^(Boku wa tōkyō e iku|Sora ga aoi|Baby kimi dake|Yoru ni kakeru)$' && echo "ok   the line being sung" || echo "FAIL the line being sung: $($m lyrics line)"; shot find
    $m panel toggle music > /dev/null; sleep .8; shot panel; $m panel close > /dev/null
    $m config set lyrics.latin false > /dev/null; sleep .5; $m lyrics line | grep -qE '僕|空|君|夜' && echo "ok   the original script when asked for" || echo "FAIL the original script: $($m lyrics line)"; $m config set lyrics.latin true > /dev/null
    $m lyrics earlier; $m lyrics earlier; check "the timing can be shifted" "$($m lyrics state | cut -d' ' -f3)" 0.4
    asked=$(wc -l < "$MONOLIT_NET/asked"); $m stop > /dev/null 2>&1; sleep .6; start 3; check "the second time it comes from the cache" "$($m lyrics state | cut -d' ' -f1) $(($(wc -l < "$MONOLIT_NET/asked") - asked))" "found 0"
    check "and the shift is remembered" "$($m lyrics state | cut -d' ' -f3)" 0.4
    $m stop > /dev/null 2>&1; sleep .5; rm -rf "$cache/lyrics"; touch "$MONOLIT_NET/down"; start 5; check "without a network" "$($m lyrics state | cut -d' ' -f1)" offline
else
    layout '[{"style": "blocks", "w": 22, "h": 8}, {"style": "giant", "x": 23, "w": 22, "h": 8}, {"style": "pile", "y": 8, "w": 22, "h": 8}, {"style": "list", "x": 23, "y": 8, "w": 12, "h": 7}, {"style": "stack", "x": 35, "y": 8, "w": 11, "h": 4}, {"style": "strip", "x": 35, "y": 12, "w": 11, "h": 2}]' 
    python3 - "$cfg/lrc/Contoh Artis - Tinggal Kita Berdua.lrc" <<'P'
import sys
lines = ["Lampu kota mulai padam", "Tinggal kita berdua di sini", "Menunggu pagi datang lagi, sayang"]
f = lambda t: "%02d:%05.2f" % divmod(t, 60)
with open(sys.argv[1], "w") as o:
    for i in range(50):
        t, w = 60 + i * 3, lines[i % 3].split()
        o.write(f"[{f(t)}]" + " ".join(f"<{f(t + k * .5)}>{x}" for k, x in enumerate(w)) + "\n")
P
    echo "{\"wallpaper\": \"$WALL\", \"style\": \"stones\", \"lyrics\": {\"folder\": \"$cfg/lrc\", \"online\": false}}" > "$cfg/config.json"
    python3 tests/fake-apps.py "$WALL" > /dev/null 2>&1 & fake=$!; trap 'kill $fake' EXIT; sleep .5; start 4.2
    shot looks; sleep .9; shot looks-later; for s in blocks giant pile; do layout "[{\"style\": \"$s\", \"w\": 22, \"h\": 8, \"anchor\": \"bottom-left\"}]"; sleep 2.6; echo "$s: $(tools/measure.sh $shell 3)"; done
    r=$(qs -p "$PWD" ipc call geometry report); check "everything lies where it should" "$r" ""
    $m media toggle > /dev/null; sleep 1; echo "paused: $(tools/measure.sh $shell 2)"
    $m editor open desktop > /dev/null; sleep 1.6; shot editor
fi
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg' "$out/shell-$part.log" | sort | uniq -c)" ""
