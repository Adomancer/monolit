# Takes the pictures and clips of the README in a session of its own, with made-up content and nothing of yours.
# Run: python3 tools/showcase/walls.py WALLS; WALLS=... tools/nested.sh tools/showcase/record.sh OUTPUT_DIR PART
# PART: stills, light, tour, overview, wall or styles. Then: tools/showcase/encode.sh OUTPUT_DIR
out=$1 part=$2; mkdir -p "$out"; cfg=$MONOLIT_CONFIG_DIR; m=$PWD/bin/monolit
export XDG_DATA_HOME=$cfg/data XDG_DATA_DIRS=/usr/share XDG_STATE_HOME=$cfg/xdg LANG=en_GB.UTF-8     # only the system's own programs in the launcher
mkdir -p "$cfg/lrc" "$XDG_DATA_HOME"
python3 - "$cfg/lrc/Monolit - Black Stone.lrc" "$MONOLIT_STATE_DIR/usage.json" "$WALLS/ember.png" "$cfg/cover.png" <<'P'
import sys, json, datetime
from PIL import Image
# Words of our own, each with its length in seconds.
song = [[("Lights", .45), ("go", .3), ("out", .75), ("across", .6), ("the", .25), ("town", 1.05)],
        [("Slow", .8), ("and", .25), ("heavy,", .7), ("coming", .55), ("down", 1.1)],
        [("夜の", .6), ("街に", .6), ("光が", .65), ("降る", 1.25)],
        [("Stone", .6), ("by", .25), ("stone", .6), ("we", .25), ("build", .5), ("it", .25), ("black", 1.05)],
        [("Hold", 1.0), ("the", .25), ("morning", .75), ("back", 1.4)]]
at = lambda t: "%02d:%05.2f" % divmod(t, 60)
t = 2.0
with open(sys.argv[1], "w") as o:
    while t < 200:
        for words in song:
            o.write(f"[{at(t)}]"); k = t
            for w, d in words: o.write(f"<{at(k)}>{w} "); k += d
            o.write("\n"); t = k + .12
day = lambda b: str(datetime.date.today() - datetime.timedelta(days=b))
apps = {"kitty": 8200, "org.mozilla.firefox": 6100, "org.gnome.Nautilus": 1700, "org.gnome.Calculator": 700}
hours = [0] * 8 + [900, 2600, 3400, 2100, 300, 1500, 3300, 2400] + [0] * 8
json.dump({"version": 1, "days": {day(b): {"apps": {a: round(s * k) for a, s in apps.items()}, "hours": [round(h * k) for h in hours]} for b, k in enumerate((1, .7, 1.25, .35, .9, 1.1, .6))},
           "limits": {"org.mozilla.firefox": 120}, "told": {"org.mozilla.firefox": day(0)}}, open(sys.argv[2], "w"))
Image.open(sys.argv[3]).crop((780, 80, 1400, 700)).save(sys.argv[4])
P
config() { printf '{"version": 1, "style": "%s", "wallpaper": "%s/%s.png", "wallpapers": "%s", "look": {"mode": "%s"}, "weather": {"place": "Kyoto"}, "lyrics": {"folder": "%s/lrc", "online": false}}' "$1" "$WALLS" "$2" "$WALLS" "${3:-dark}" "$cfg" > "$cfg/config.json"; }
node --input-type=module -e 'import * as L from "./logic/layout.mjs"; const w = JSON.parse(process.argv[1]).map((v, i) => Object.assign({ id: "w" + i, anchor: "bottom-left", x: 0, y: 0, options: {} }, v)); console.log(L.serialize({ desktop: w, lock: L.defaults().lock }))' \
    '[{"type":"clock","style":"date","w":8,"h":4},{"type":"weather","style":"block","x":8,"w":6,"h":4},{"type":"music","style":"strip","y":4,"w":14,"h":2},{"type":"lyrics","style":"blocks","anchor":"bottom-right","w":18,"h":6}]' > "$cfg/layout.json"
shot() { grim -o "$SCREEN" "$out/$1.png"; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"${3:-}\", key = \"$1\" })" > /dev/null; sleep "${2:-.5}"; }
go() { hyprctl dispatch "hl.dsp.focus({ workspace = \"$1\" })" > /dev/null; sleep .3; }
panel() { $m panel toggle "$1" > /dev/null; sleep "${2:-1.5}"; }
shut() { $m panel close > /dev/null; sleep "${1:-.5}"; }
term() { kitty --config NONE -o remember_window_size=no --title "$3" -o background="$1" -o foreground=#d8d6e0 -o font_size=15 -o window_padding_width=12 -o cursor_blink_interval=0 -o shell_integration=disabled sh -c "$2; exec sleep 300" > /dev/null 2>&1 & sleep .7; }
code() { echo "bat --color=always --style=numbers --paging=never --theme=base16 -r 1:60 $1 2> /dev/null || head -60 $1"; }
windows() {
    go 1; term "#14121c" "$(code logic/wall.mjs)" "wall.mjs"; term "#1c1418" "ls --color=always -C logic surfaces services" "Files of the shell"; term "#10181c" "git --no-pager log --oneline --color=always -30" "History"
    go 2; term "#14181c" "$(code README.md)" "README.md"; go 4; term "#181420" "$(code theme/Metrics.qml)" "Metrics.qml"; term "#1a1612" "ls --color=always tests" "Tests"; go 1
}
rec() { wf-recorder -y -o "$SCREEN" -r 60 -c libopenh264 -p b=40000000 -x yuv420p -f "$out/$1.mp4" > "$out/$1.rec" 2>&1 & rec=$!; sleep 1; }
cut() { kill -INT $rec; wait $rec; }
TITLE="Black Stone" ARTIST="Monolit" LENGTH=214 python3 tests/fake-apps.py "$cfg/cover.png" > /dev/null 2>&1 & fake=$!; trap 'kill $fake' EXIT
mkdir -p "$cfg/cache"; [ ! -s "$WALLS/tones.json" ] || cp "$WALLS/tones.json" "$cfg/cache/"
case $part in light) config slabs glacier light ;; styles) config stones coral ;; *) config stones ember ;; esac
# Monolit's own rules and keys, then a little room between the windows.
hyprctl eval "dofile('$PWD/hypr/monolit.lua')" > /dev/null
hyprctl eval "hl.config({ general = { gaps_in = 4, gaps_out = 10, border_size = 0 }, decoration = { rounding = 14 }, animations = { enabled = true } })"
qs -p "$PWD" --no-color > "$out/$part.log" 2>&1 & sleep 5; python3 tests/pointer.py move 960 1079 2> /dev/null
# The colours of the pictures, looked at once and kept for the other parts.
for _ in $(seq 60); do [ ! -s "$cfg/cache/tones.json" ] || break; sleep .5; done; cp "$cfg/cache/tones.json" "$WALLS/"
case $part in
stills)
    shot desktop
    panel launcher; python3 tests/type.py "fi"; sleep .9; shot launcher; shut
    notify-send -a Calendar "Tea with Hana" "15:30, the place by the river"; notify-send -a Backup "Backup finished" "412 files, nothing failed"; sleep 7
    for p in system audio today music wellbeing power keys; do panel $p; shot $p; shut; done
    $m settings toggle > /dev/null; sleep 1.4; shot settings; $m settings toggle > /dev/null; sleep .5
    $m editor open desktop > /dev/null; sleep 1.4; shot editor; $m editor cancel > /dev/null; sleep .5
    windows; panel overview; shot overview; shut; go 5; panel wallpaper 1; for _ in 1 2 3 4 5; do key Right .4; done; sleep 1; shot wallpaper; shut ;;
light) panel music; shot light-music; shut ;;
tour)
    windows; go 5; rec tour; sleep .8
    panel launcher .5; for c in f i r e; do python3 tests/type.py "$c"; sleep .16; done; sleep .9; shut .3
    panel system 1.5; shut .2; panel music 2.6; shut .2; panel today 1.5; shut .3
    go 1; sleep .6; panel overview 1.3; key Right .9; key Right .6; key Right .8; key Escape .8; go 5
    panel wallpaper 1.5; for k in Right Down Right Right Up Right; do key $k .5; done; sleep .5; key Return 1.6
    $m mode set light > /dev/null; sleep 1.2; panel music 1.8; shut .4; $m mode set dark > /dev/null; sleep 1; cut ;;
overview) windows; rec overview; sleep .7; panel overview 1.4; key Right 1.1; key Left .8; key Right 1.1 SHIFT; key Right .7; key Right 1.1; key Return 1.6; cut ;;
wall) go 5; rec wall; sleep .7; panel wallpaper 1.6; for k in Right Right Down Right Right Up Right; do key $k .55; done; sleep .4; key Return 2; cut ;;
styles) panel music 1; rec styles; sleep 1.2; for s in carved slabs stones; do $m style set $s > /dev/null; sleep 2; done; cut ;;
esac
grep -vE 'INFO|portal|qt.svg' "$out/$part.log"
