# Monitors: applying, going back, keeping and resetting. Run: tools/nested.sh tests/displays-session.sh OUTPUT_DIR STYLE
# The style "stones" also waits out the 15 seconds and goes through a config reload.
# STYLE may be "more": rotation, rate, place and a broken file, in Indonesian.
style=$2; out=$1/$style; mkdir -p "$out"; m=$PWD/bin/monolit; file=$MONOLIT_CONFIG_DIR/monitors.json
echo "{\"wallpaper\": \"$WALL\", \"style\": \"$style\"}" > "$MONOLIT_CONFIG_DIR/config.json"
hyprctl eval "dofile('$PWD/hypr/monolit.lua')" > /dev/null
qs -p "$PWD" --no-color > "$out/shell.log" 2>&1 & sleep 2.2
if grep -m5 "caused by" "$out/shell.log"; then echo "FAIL $style: the shell did not load"; exit 1; fi
check() { if [ "$2" = "$3" ]; then echo "ok   $style: $1"; else echo "FAIL $style: $1: got '$2', wanted '$3'"; fi; }
shot() { grim -o "$SCREEN" "$out/$1.png"; r=$(qs -p "$PWD" ipc call geometry report); [ -z "$r" ] || echo "$r" | sed "s/^/FAIL $style $1 -> /"; }
call() { qs -p "$PWD" ipc call displays "$@"; }
key() { hyprctl dispatch "hl.dsp.send_shortcut({ mods = \"${2:-}\", key = \"$1\" })" > /dev/null; sleep .1; }
now() { hyprctl monitors -j | python3 -c "import json,sys; print(next('%g' % m['$1'] for m in json.load(sys.stdin) if m['name']=='TEST'))"; }
if [ "$style" = more ]; then
    $m config set language id > /dev/null; $m config set style slabs > /dev/null
    hyprctl output create headless SECOND > /dev/null; sleep 1.2
    call change TEST '{"turn": 1}' > /dev/null; sleep .9; check "rotation" "$(now transform)" 1; shot turned; call revert; sleep .7; check "upright again" "$(now transform)" 0
    call change TEST '{"hz": 75}' > /dev/null; sleep .9; check "refresh rate" "$(now refreshRate)" 75; call revert; sleep .7; check "and back" "$(now refreshRate)" 60
    second() { hyprctl monitors -j | python3 -c 'import json,sys; d={m["name"]: m for m in json.load(sys.stdin)}; t, s = d["TEST"], d["SECOND"]; print("left" if s["x"] + s["width"] <= t["x"] else "right" if s["x"] >= t["x"] + t["width"] else "other")'; }
    for side in left right; do call change SECOND "{\"place\": \"auto-$side\"}" > /dev/null; sleep .9; check "place $side" "$(second)" $side; call revert; sleep .7; done
    hyprctl output remove SECOND > /dev/null; sleep .6
    python3 tests/pointer.py click 960 540; $m settings toggle > /dev/null; sleep .9; for _ in 1 2 3 4; do key Page_Down CTRL; done; sleep .5; shot page
    qs -p "$PWD" kill; sleep .5; echo '{ broken' > "$file"; qs -p "$PWD" --no-color > "$out/shell2.log" 2>&1 & sleep 2.2
    call scale TEST 1.25 > /dev/null; sleep .5; check "a broken file: nothing is stored" "$(call keep)" false; check "and it is left alone" "$(cat "$file")" "{ broken"
    exit
fi
$m settings toggle > /dev/null; sleep .9; for _ in 1 2 3 4; do key Page_Down CTRL; done; sleep .4; shot page
# The arrow that makes things larger on the Scale row, then Apply.
python3 tests/pointer.py click 1480 418; sleep .4; shot draft
check "a draft changes nothing" "$(now scale)" 1
python3 tests/pointer.py click 911 630; sleep 1.2; shot countdown
check "Apply reaches Hyprland" "$(now scale)" 1.2
check "it is not stored yet" "$(ls "$file" 2>/dev/null)" ""
check "nothing else can be applied meanwhile" "$(call scale TEST 1.5)" false; key Escape; sleep .7; check "going back" "$(now scale)" 1
if [ "$style" = stones ]; then
    call scale TEST 1.5 > /dev/null; sleep .6; check "applied again" "$(now scale)" 1.5
    [ -z "$(hyprctl clients -j | grep Monolit)" ] || $m settings toggle > /dev/null; sleep 15.6; check "no answer goes back by itself" "$(now scale)" 1
    call mode TEST 1280 720 > /dev/null; sleep .8; check "a new resolution" "$(now width)x$(now height)" 1280x720; shot small; call revert; sleep .8; check "and back" "$(now width)x$(now height)" 1920x1080
    call scale TEST 1.25 > /dev/null; sleep .5; check "Keep stores it" "$(call keep; ls "$file")" "$(printf 'true\n%s' "$file")"
    hyprctl reload > /dev/null; sleep 1.5; check "and it survives a reload" "$(now scale)" 1.25
    # The reload also forgot what the test itself had set.
    window=$(hyprctl monitors -j | python3 -c 'import json,sys; print(next(m["name"] for m in json.load(sys.stdin) if m["name"]!="TEST"))')
    hyprctl eval "hl.monitor({ output = '$window', disabled = true }) dofile('$PWD/hypr/monolit.lua')" > /dev/null; sleep .8
    $m settings toggle > /dev/null; sleep .8; for _ in 1 2 3 4; do key Page_Down CTRL; done; sleep .4; shot saved
    hyprctl output create headless SECOND > /dev/null; sleep 1.2; shot two; hyprctl output remove SECOND > /dev/null; sleep .6; $m settings toggle > /dev/null
    check "Reset" "$(call forget TEST)" true; sleep 1.5; check "leaves it to the config" "$(now scale) $(grep -c TEST "$file")" "1 0"
fi
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg' "$out/shell.log" | sort | uniq -c)" ""
