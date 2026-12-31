#!/usr/bin/env bash
# The exact position of a song in an MPRIS player. Usage: playhead.sh BUS_NAME. From me-shell.
#
# Firefox rounds the position to whole seconds, so one reading can be almost a second off. This waits for the moment
# the number changes and prints "exact MICROSECONDS". After that two looks a second are enough, and it measures again
# when they no longer fit (someone moved the song). "coarse" is a first guess until the exact one is there.
# A player that never reports a position (always 0) prints nothing and is asked less and less, at most every 4 seconds,
# until the number moves.

bus=$1
exec {idle}<> <(:)
nap() { read -rt "$1" -u "$idle"; }
now() { printf -v "$1" %s "${EPOCHREALTIME//[!0-9]/}"; }
get() {
    local r
    r=$(busctl --user get-property "$bus" /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player Position 2>/dev/null) || exit 0
    pos=${r#x }
}

measure() {
    local first i
    get
    first=$pos
    if ((pos % 1000000)); then
        now at
        echo "exact $pos"
        return
    fi
    ((pos > 0)) && echo "coarse $((pos + 500000))"
    for ((i = 0; i < 40; i++)); do
        nap 0.03
        get
        if ((pos != first)); then
            now at
            echo "exact $pos"
            return
        fi
    done
    # Not moving: not started or not supported
    at=0
}

at=0
wait=500
measure
while :; do
    if ((at == 0)); then
        printf -v pause '%d.%03d' $((wait / 1000)) $((wait % 1000))
        nap "$pause"
        base=$pos
        get
        if ((pos != base)); then
            wait=500
            measure
        else
            wait=$((wait < 2000 ? wait * 2 : 4000))
        fi
        continue
    fi
    wait=500
    nap 0.5
    base=$pos
    get
    now t
    # Difference with our own clock; rounding down puts it between -1 and 0 seconds
    off=$((pos - base - (t - at)))
    if ((off > 150000 || off < -1150000)); then
        measure
    else
        pos=$base
    fi
done
