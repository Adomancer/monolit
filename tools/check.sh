#!/usr/bin/env bash
# Every check that needs no desktop, side by side. Ends with an error if one of them fails. Usage: tools/check.sh
cd "$(dirname "$0")/.." || exit 1
t=$(mktemp -d); trap 'rm -rf -- "$t"' EXIT
names=()
# The output is looked through as well, because the scripts go on after a check that fails.
check() { local name=$1; shift; names+=("$name"); { "$@" > "$t/$name" 2>&1; echo $? > "$t/$name.code"; } & }
scripts() { local f bad=0; for f in install.sh bin/monolit tools/*.sh tools/showcase/*.sh packaging/*.sh packaging/aur/PKGBUILD tests/*.sh; do bash -n "$f" || bad=1; done; return $bad; }
check logic node --test 'tests/*.test.mjs'
check tokens node tools/check-tokens.mjs
check scripts scripts
check install tests/install.sh
check menu tests/install-menu.sh
check apps tests/apps.sh
check package tests/package.sh
wait
bad=0
for name in "${names[@]}"; do
    if [ "$(cat "$t/$name.code")" = 0 ] && ! grep -q '^FAIL' "$t/$name"; then echo "ok   $name"; grep '^skip' "$t/$name"
    else bad=1; echo "FAIL $name"; grep -vE '^ok |^# Subtest|^ +(---|\.\.\.|duration_ms|type:)' "$t/$name" | head -60; fi
done
exit $bad
