#!/usr/bin/env bash
# Removes what install.sh added. Settings in ~/.config/monolit stay unless --purge is given.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
conf=${XDG_CONFIG_HOME:-$HOME/.config}
# The files of a package belong to the package manager; only what was set up for this user goes.
packaged=; [ ! -e "$root/packaged" ] || packaged=1
[ "$packaged" ] || [ "$root" = "${XDG_DATA_HOME:-$HOME/.local/share}/monolit" ] || { echo "monolit: $root is a working copy, not an installed one" >&2; exit 1; }
[ "$packaged" ] || [ -z "$(git -C "$root" status --porcelain)" ] || { echo "monolit: $root has files of yours in it; move them first" >&2; git -C "$root" status --short >&2; exit 1; }
"$root/bin/monolit" stop > /dev/null 2>&1 || true
"$root/tools/apps.sh" off || true
hypr=$conf/hypr/hyprland.lua
if grep -qs -- '-- monolit$' "$hypr"; then
    cp -p "$hypr" "$hypr.with-monolit"
    # Writing into the file keeps it a symlink if it is one.
    grep -v -- '-- monolit$' "$hypr.with-monolit" > "$hypr" || true
fi
[ "$(readlink "$HOME/.local/bin/monolit" || true)" = "$root/bin/monolit" ] && rm "$HOME/.local/bin/monolit"
if [ "${1:-}" = --purge ]; then rm -rf -- "$conf/monolit"; echo "Settings removed."; else echo "Settings are still in $conf/monolit."; fi
[ ! "$packaged" ] || { echo "Monolit is out of Hyprland. Now remove the package monolit with your package manager."; exit 0; }
cd /; rm -rf -- "$root"
echo "Monolit is removed. Packages were left alone."
