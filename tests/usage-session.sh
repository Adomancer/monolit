# Screen time. Run: tools/nested.sh tests/usage-session.sh OUTPUT_DIR PART     PART: count, carved, slabs or stones
out=$1; part=$2; mkdir -p "$out"; m=$PWD/bin/monolit; cfg=$MONOLIT_CONFIG_DIR; file=$cfg/usage.json
export XDG_STATE_HOME=$cfg/xdg; mkdir -p "$XDG_STATE_HOME/serpantinum/focustime"; style=stones; [ "$part" = count ] || style=$part
echo "{\"wallpaper\": \"$WALL\", \"style\": \"$style\"}" > "$cfg/config.json"
# Made-up days: some of Monolit's own, and a database like Serpantinum's.
python3 - "$file" "$part" "$XDG_STATE_HOME/serpantinum/focustime/focustime.db" <<'P'
import datetime, json, sqlite3, sys
path, part, db = sys.argv[1:]
day = lambda back: str(datetime.date.today() - datetime.timedelta(days=back))
c = sqlite3.connect(db)
c.execute("CREATE TABLE focus_log (log_date TEXT, app_class TEXT, seconds INTEGER, app_title TEXT, PRIMARY KEY (log_date, app_class))")
c.execute("CREATE TABLE focus_hourly (log_date TEXT, hour INTEGER, app_class TEXT, seconds INTEGER, PRIMARY KEY (log_date, hour, app_class))")
for back in range(1, 4):
    for app, s in (("kitty", 600 * back), ("Locked", 999)):
        c.execute("INSERT INTO focus_log VALUES (?, ?, ?, 'secret title')", (day(back), app, s)); c.execute("INSERT INTO focus_hourly VALUES (?, 9, ?, ?)", (day(back), app, s))
c.commit()
if part != "count":
    use = lambda k: {"kitty": 9000 * k, "org.gnome.Nautilus": 5400 * k, "org.gnome.Calculator": 1500 * k, "An app with a very long name that no desktop file explains": 700 * k}
    hours = [0] * 7 + [600, 2400, 3600, 3000, 0, 1200, 3600, 2800, 1500, 0, 0, 900, 2000, 0, 0, 0, 0]
    days = {day(b): {"apps": {a: round(s) for a, s in use(k).items()}, "hours": hours} for b, k in enumerate((1, .6, 1.5, 0, .9, 1.2, .4)) if k}
    json.dump({"version": 1, "days": days, "limits": {"kitty": 120}, "told": {"kitty": day(0)}}, open(path, "w"))
P
qs -p "$PWD" --no-color > "$out/shell-$part.log" 2>&1 & sleep 2.4
if grep -m5 "caused by" "$out/shell-$part.log"; then echo "FAIL the shell did not load"; exit 1; fi
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
near() { if [ "$2" -ge "$3" ] && [ "$2" -le "$4" ]; then echo "ok   $1 ($2 s)"; else echo "FAIL $1: got '$2', wanted $3 to $4"; fi; }
shot() { grim -o "$SCREEN" "$out/$part-$1.png"; }
ipc() { qs -p "$PWD" ipc call "$@"; }
lies() { r=$(ipc geometry report | head -8); check "$1 lies where it should" "$r" ""; }
total() { ipc usage total; }
read_file() { python3 -c "import json; d=json.load(open('$file')); print($1)"; }
if [ "$part" = count ]; then
    check "nothing counts without a window" "$(total)" 0
    kitty sh -c 'sleep 58' > /dev/null 2>&1 & sleep 1; a=$(total); sleep 3; near "a focused window counts" $(($(total) - a)) 2 4
    ipc usage locked true; a=$(total); sleep 2.5; near "nothing while locked" $(($(total) - a)) 0 0; ipc usage locked false
    a=$(total); sleep 2; near "and on after unlocking" $(($(total) - a)) 1 3
    ipc usage hurry 2 1500; python3 tests/pointer.py click 700 700; sleep 3.5; a=$(total); sleep 2; near "nothing while nobody is there" $(($(total) - a)) 0 0
    python3 tests/pointer.py click 800 700; sleep .3; a=$(total); sleep 1; near "and on when someone is back" $(($(total) - a)) 1 2
    ipc usage hurry 120 1500; sleep .3; python3 tests/pointer.py click 700 700; a=$(total); p=$(pgrep -f "qs -p $PWD" | head -1); kill -STOP $p; sleep 3; kill -CONT $p; sleep .2; near "a sleep is left out" $(($(total) - a)) 0 1
    ipc usage hurry 120 60000
    $m config set wellbeing.track false > /dev/null; a=$(total); sleep 2.5; near "nothing when it is off" $(($(total) - a)) 0 0; $m config set wellbeing.track true > /dev/null
    $m stop > /dev/null; sleep .7; check "leaving saves it, by app" "$(read_file '[list(x["apps"]) for x in d["days"].values()][0]')" "['kitty']"
    # Just under a limit of 15 minutes.
    python3 - "$file" <<'P'
import datetime, json, sys
d = json.load(open(sys.argv[1])); t = str(datetime.date.today())
d["days"][t]["apps"]["kitty"] = 899; d["limits"] = {"kitty": 15}; json.dump(d, open(sys.argv[1], "w"))
P
    qs -p "$PWD" --no-color >> "$out/shell-$part.log" 2>&1 & sleep 3.5
    total > /dev/null; sleep .6; check "a limit tells once" "$($m notifications count)" 1; shot limit; sleep 1.5; total > /dev/null; sleep .4; check "and only once" "$($m notifications count)" 1
    $m stop > /dev/null; sleep .5; echo '{ broken' > "$file"; qs -p "$PWD" --no-color >> "$out/shell-$part.log" 2>&1 & sleep 3; total > /dev/null; $m stop > /dev/null; sleep .5
    check "a broken file is left alone" "$(cat "$file")" "{ broken"
    # The real lock, with nobody typing a password: it tells the shell by itself.
    echo '{"version": 1}' > "$file"; qs -p "$PWD" --no-color >> "$out/shell-$part.log" 2>&1 & sleep 2.5
    a=$(total); sleep 2; near "counting before the lock" $(($(total) - a)) 1 3
    $m lock; sleep 1; a=$(total); sleep 2.5; near "the real lock stops it" $(($(total) - a)) 0 0
else
    $m panel toggle wellbeing > /dev/null; sleep .8; shot panel; lies "the panel"
    python3 tests/pointer.py click 1735 $([ $part = stones ] && echo 408 || echo 330); sleep .4; shot day; lies "another day"
    case $part in carved) y=590;; slabs) y=650;; *) y=703;; esac
    python3 tests/pointer.py click 1600 $y; sleep .4; shot limit; lies "an open limit"; [ $part != stones ] || { python3 tests/pointer.py click 1880 763; sleep .3; ipc usage save; check "the arrow raises a limit" "$(read_file 'd["limits"]["kitty"]')" 180; python3 tests/pointer.py click 1455 763; sleep .3; }; python3 tests/pointer.py click 1600 $y; sleep .3
    $m config set language id > /dev/null; sleep .4; shot indonesian; lies "Indonesian"; $m config set language en > /dev/null; $m panel close; sleep .3
    $m panel toggle today > /dev/null; sleep .7; shot today; lies "the Today panel"; $m panel close; sleep .3
    hyprctl eval "dofile('$PWD/hypr/monolit.lua')" > /dev/null; $m settings toggle; sleep .8; python3 tests/pointer.py click 1421 686; sleep .5; shot settings; lies "the settings page"
    python3 tests/pointer.py scroll 1100 700 20; sleep .4; shot settings-end
    y=$(python3 - "$out/$part-settings-end.png" <<'P'
from PIL import Image
import sys
im = Image.open(sys.argv[1]).convert("L")   # the two last buttons are dark patches in lighter rows
dark = [im.getpixel((1494, y)) < 16 for y in range(300, 940)]
runs, start = [], None
for i, d in enumerate(dark + [False]):
    if d and start is None: start = i
    if not d and start is not None:
        if 30 <= i - start <= 42: runs.append(300 + (start + i) // 2)
        start = None
print(*runs[-2:])
P
)
    set -- $y; python3 tests/pointer.py click 1470 "$1"; sleep 1
    check "import: all of the database but its own states" "$(read_file 'sum(sum(x["apps"].values()) for x in d["imported"].values())')" 3600; shot imported
    check "no window titles are kept" "$(grep -c secret "$file")" 0
    python3 tests/pointer.py click 1470 "$1"; sleep .8; check "importing again adds nothing" "$(read_file 'sum(sum(x["apps"].values()) for x in d["imported"].values())')" 3600
    python3 tests/pointer.py click 1470 "$2"; sleep .4; check "one press does not clear" "$(read_file 'len(d["imported"])')" 3; shot sure
    python3 tests/pointer.py click 1470 "$2"; sleep .6; check "the second does, and keeps limits" "$(read_file '(len(d["days"]), len(d["imported"]), d["limits"])')" "(0, 0, {'kitty': 120})"
    $m settings toggle; $m panel toggle wellbeing > /dev/null; sleep .8; shot empty; lies "the empty panel"
fi
check "no QML warnings" "$(grep -vE 'INFO|portal|qt.svg|usage.json is broken' "$out/shell-$part.log" | sort | uniq -c)" ""
