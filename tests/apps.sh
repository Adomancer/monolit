#!/usr/bin/env bash
# Connects kitty and Ski to Monolit's colours and lets them go again, in a throwaway home with stand-ins for both.
cd "$(dirname "$0")/.." || exit 1
t=$(mktemp -d); trap 'rm -rf -- "$t"' EXIT
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', wanted '$3'"; fi; }
mkdir -p "$t/fake" "$t/home/dots" "$t/home/.config/kitty" "$t/home/.config/ski"
for p in kitty ski; do printf '#!/bin/sh\n' > "$t/fake/$p"; chmod +x "$t/fake/$p"; done
export HOME=$t/home PATH=$t/fake:$PATH MONOLIT_TEST=1; unset XDG_CONFIG_HOME XDG_STATE_HOME MONOLIT_CONFIG_DIR MONOLIT_STATE_DIR
k=$HOME/.config/kitty/kitty.conf; s=$HOME/.config/ski/settings.json; theme=$HOME/.local/state/ski/themes/monolit.json; colors=$HOME/.config/monolit/colors
# A kitty.conf that is a link, as in many dotfiles.
printf 'font_size 16\n' > "$HOME/dots/kitty.conf"; ln -s "$HOME/dots/kitty.conf" "$k"
printf '{\n  "theme": "nord",\n  "scale": 1.0\n}\n' > "$s"; cp "$k" "$t/k"; cp "$s" "$t/s"
bin/monolit apps on > /dev/null; check "on" "$(grep -c "include " "$k") $(sed -n 's/.*"theme": "\(.*\)",/\1/p' "$s") $(ls "$theme")" "2 custom:monolit $theme"
check "the link stays, with a backup" "$(readlink "$k") $(cat "$k".before-monolit-*)" "$HOME/dots/kitty.conf font_size 16"
bin/monolit apps on > /dev/null; check "twice changes nothing" "$(grep -c "include " "$k") $(ls "$k".before-monolit-* | wc -l) $(cat "$HOME/.local/state/monolit/ski-theme")" "2 1 nord"
mkdir -p "$colors"; echo '{ "accent": "#123456" }' > "$colors/ski.json"; tools/apps.sh sync; check "new colours reach Ski" "$(cat "$theme")" '{ "accent": "#123456" }'
echo 'font_size 20' >> "$k"; bin/monolit apps off > /dev/null; check "off, and later lines stay" "$(cat "$k" | tr '\n' ' ')$(cmp "$s" "$t/s" && echo same)" "font_size 16 font_size 20 same"
check "nothing is left behind" "$(ls "$theme" "$HOME/.local/state/monolit/ski-theme" 2> /dev/null)" ""
tools/apps.sh sync; check "without a connection Ski is left alone" "$(ls "$theme" 2> /dev/null)" ""
rm "$k" "$s"; bin/monolit apps on > /dev/null; check "without any config" "$(head -1 "$k") $(grep -c custom:monolit "$s")" "font_size 13 1"
