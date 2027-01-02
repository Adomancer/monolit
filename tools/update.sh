#!/usr/bin/env bash
# update.sh update: go to the newest release. update.sh rollback: go back to the version before the last update.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd); cd "$root"
[ ! -e packaged ] || { echo "monolit: this is $(cat packaged) from a package, so your package manager updates it" >&2; exit 1; }
note=$(git rev-parse --absolute-git-dir)/monolit-previous
[ "$root" = "${XDG_DATA_HOME:-$HOME/.local/share}/monolit" ] || { echo "monolit: $root is a working copy, update it with git" >&2; exit 1; }
[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "monolit: files in $root were changed, nothing was updated" >&2; exit 1; }
now=$(git rev-parse HEAD)
if [ "$1" = rollback ]; then
    [ -s "$note" ] || { echo "monolit: there is no earlier version to go back to" >&2; exit 1; }
    to=$(cat "$note")
else
    git fetch -q --tags origin
    to=$(git tag --list 'v*' --sort=-v:refname | head -1)
    [ -n "$to" ] || { echo "No release yet."; exit 0; }
    [ "$(git rev-parse "$to^{commit}")" != "$now" ] || { echo "Already on $to."; exit 0; }
fi
git checkout -q --detach "$to"
echo "$now" > "$note"
echo "Now on $(git describe --tags --always)."
if bin/monolit status > /dev/null 2>&1; then bin/monolit restart; fi
