#!/usr/bin/env bash
# update.sh update: go to the newest release. update.sh rollback: go back to the version before the last update.
# update.sh look: say what is installed and what is newest, and change nothing: "package|working|changed|release VERSION [NEWEST]".
# update.sh button TITLE TEXT: update for the settings window, which ends with the old shell. The new one shows the message.
# Ends with 3 when the releases could not be reached.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd); cd "$root"
home=${XDG_DATA_HOME:-$HOME/.local/share}/monolit
export GIT_TERMINAL_PROMPT=0
if [ "$1" = button ]; then
    log=${MONOLIT_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/monolit}/update.log; mkdir -p "$(dirname "$log")"
    code=0; "$0" update > "$log" 2>&1 < /dev/null || code=$?
    if [ $code != 0 ]; then timeout 5 qs -p "$root" ipc call updates failed $code > /dev/null 2>&1 || true; exit $code; fi
    for _ in $(seq 40); do ! timeout 2 bin/monolit status > /dev/null 2>&1 || break; sleep 0.25; done
    exec notify-send -a Monolit -i "$root/assets/logo/icon.svg" -- "$2" "$3"
fi
if [ "$1" = look ]; then
    if [ -e packaged ]; then echo "package $(cat packaged)"; exit 0; fi
    version=$(git describe --tags --always 2> /dev/null || echo "?")
    [ "$root" = "$home" ] || { echo "working $version"; exit 0; }
    [ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "changed $version"; exit 0; }
    tags=$(timeout 20 git ls-remote --refs --tags origin 'v*' 2> /dev/null) || exit 3
    newest=$(sed 's#.*refs/tags/##' <<< "$tags" | sort -V | tail -1)
    # Right on a release there may be nothing newer; the name decides, because one commit can have several.
    git tag --points-at HEAD | grep -qxF -- "$newest" && version=$newest
    echo "release $version $newest"; exit 0
fi
[ ! -e packaged ] || { echo "monolit: this is $(cat packaged) from a package, so your package manager updates it" >&2; exit 1; }
note=$(git rev-parse --absolute-git-dir)/monolit-previous
[ "$root" = "$home" ] || { echo "monolit: $root is a working copy, update it with git" >&2; exit 1; }
[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "monolit: files in $root were changed, nothing was updated" >&2; exit 1; }
now=$(git rev-parse HEAD)
if [ "$1" = rollback ]; then
    [ -s "$note" ] || { echo "monolit: there is no earlier version to go back to" >&2; exit 1; }
    to=$(cat "$note")
else
    timeout 60 git fetch -q --tags origin || { echo "monolit: the releases could not be reached" >&2; exit 3; }
    to=$(git tag --list 'v*' --sort=-v:refname | head -1)
    [ -n "$to" ] || { echo "No release yet."; exit 0; }
    [ "$(git rev-parse "$to^{commit}")" != "$now" ] || { echo "Already on $to."; exit 0; }
fi
git checkout -q --detach "$to"
echo "$now" > "$note"
echo "Now on $(git describe --tags --always)."
if bin/monolit status > /dev/null 2>&1; then bin/monolit restart; fi
