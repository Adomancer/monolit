#!/usr/bin/env bash
# Makes the README's files out of what record.sh has left. Usage: tools/showcase/encode.sh RECORDED_DIR
cd "$(dirname "$0")/../.." || exit 1
in=$1 to=.github/showcase
clip() { [ ! -s "$in/$1.mp4" ] || ffmpeg -v error -y -ss "$4" -i "$in/$1.mp4" -vf "fps=24,scale=$2:-1:flags=lanczos" -c:v libwebp_anim -q:v "$3" -compression_level 4 -loop 0 -an "$to/$1.webp"; }
still() { [ ! -s "$in/$1.png" ] || ffmpeg -v error -y -i "$in/$1.png" -vf "$2" -c:v libwebp -q:v 86 "$to/$1.webp"; }
clip tour 1120 75 0.4 & clip overview 1120 75 0.4 & clip wall 1120 75 0.4 & clip styles 1120 75 0.6 & wait
for s in launcher editor keys light-music; do still $s "scale=1440:-1:flags=lanczos" & done
for s in music today wellbeing system; do still $s "crop=520:1080:1400:0" & done
still settings "crop=1122:762:399:188" & wait
