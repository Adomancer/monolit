# Settings, screenshots, text reading, recording. Run: tools/nested.sh tests/m6-session.sh OUTPUT_DIR
out=$1; m=$PWD/bin/monolit; cfg=$MONOLIT_CONFIG_DIR; shots=$cfg/shots
echo "{\"wallpaper\": \"$WALL\", \"capture\": {\"folder\": \"$shots\", \"videos\": \"$cfg/videos\"}}" > "$cfg/config.json"
# gpu-screen-recorder reads the real screen through the kernel, so it cannot see this session and must not run here.
mkdir -p "$cfg/bin"; cat > "$cfg/bin/gpu-screen-recorder" <<STANDIN
#!/usr/bin/env python3
import signal, sys
def log(line): open("$cfg/recorder.log", "a").write(line + "\\n")
def stop(*_): open(sys.argv[-1], "w").write("video"); log("stopped"); sys.exit(0)
signal.signal(signal.SIGINT, stop); log(" ".join(sys.argv[1:])); signal.alarm(20); signal.pause()
STANDIN
chmod +x "$cfg/bin/gpu-screen-recorder"; export PATH="$cfg/bin:$PATH"
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & shell=$!; sleep 2
[ -z "$(grep -m1 "Failed to load" "$out/shell.log")" ] || { grep -m3 "caused by" "$out/shell.log"; exit 1; }
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
shot() { grim -o "$SCREEN" "$out/$1.png"; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"${2:-}\", key = \"$1\" })" > /dev/null; sleep .1; }
size() { python3 -c "from PIL import Image; import glob; print('%dx%d' % Image.open(sorted(glob.glob('$shots/*.png'))[-1]).size)"; }
kitty -o font_size=40 sh -c 'clear; echo; echo " Hello Monolit 2027"; sleep 60' > /dev/null 2>&1 & sleep 1.3
$m capture picture > /dev/null; sleep .9; shot capture; python3 tests/pointer.py drag 300 200 700 500 .9 & drag=$!; sleep .8; shot capture-drag; wait $drag; sleep .9
check "area is saved at its exact size" "$(size)" 400x300
check "and copied" "$(wl-paste --list-types | head -1)" image/png
sleep 1; $m capture picture > /dev/null; sleep .8; key Return; sleep .9; check "Enter takes the whole screen" "$(size)" 1920x1080
sleep 1; $m capture picture > /dev/null; sleep .8; python3 tests/pointer.py click 960 600; sleep .9; echo "     window $(size)"
$m capture text > /dev/null; sleep .8; key Return; sleep 2.2; case "$(wl-paste -n)" in *"Hello Monolit 2027"*) echo "ok   text is read" ;; *) echo "FAIL text: $(wl-paste -n | head -3)" ;; esac
sleep .6; $m capture text > /dev/null; sleep .8; python3 tests/pointer.py drag 40 150 700 232; sleep 1.2; case "$(wl-paste -n)" in "Hello Mono"*"lit 2027") echo "ok   text in an area" ;; *) echo "FAIL area text: $(wl-paste -n)" ;; esac
$m capture picture > /dev/null; sleep .6; n=$(ls "$shots" | wc -l); key Escape; sleep .4; check "Escape takes nothing" "$(ls "$shots" | wc -l)" "$n"; check "the still is removed" "$(ls "$XDG_RUNTIME_DIR" | grep -c monolit-still)" 0
# Area recording, then whole-screen recording. The recorder is a stand-in, see above.
$m capture record > /dev/null; sleep .8; python3 tests/pointer.py drag 300 200 700 500; sleep 2; shot recording
check "records the chosen area" "$(grep -o 'region -region [^ ]*' "$cfg/recorder.log")" "region -region 400x300+$(hyprctl monitors -j | python3 -c "import json,sys; m=[m for m in json.load(sys.stdin) if m['name']=='$SCREEN'][0]; print(f\"{m['x']+300}+{m['y']+200}\")")"
$m capture stop; sleep .8; check "stopping keeps the file" "$(ls "$cfg/videos" | grep -c 'mp4$')" 1; shot recorded
$m capture record > /dev/null; sleep .8; key Return; sleep .8; check "records the whole screen" "$(tail -1 "$cfg/recorder.log" | grep -o -- "-w $SCREEN ")" "-w $SCREEN "; $m capture record > /dev/null; sleep .6; check "the same key stops it" "$(tail -1 "$cfg/recorder.log")" stopped
$m settings toggle; sleep 1; shot settings; for k in Down Down Return; do key $k; done; sleep .5; shot settings-bar
$m config set apps.colors true > /dev/null; sleep .9; check "colour files" "$(ls "$cfg/colors" | tr '\n' ' ')" "colors.json desktop gtk4.css gtk.css kitty.conf qt.conf ski.json "
$m config set language id > /dev/null; sleep .4; shot settings-id
$m settings toggle; sleep .5; echo "idle: $(tools/measure.sh $shell 3)"
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg' "$out/shell.log" | sort | uniq -c)" ""
