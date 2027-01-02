#!/usr/bin/env bash
# Copies what runs into a package, without the tests and the tools for making Monolit. Usage: packaging/files.sh DESTDIR VERSION
set -eu
cd "$(dirname "$0")/.."; to=$1/usr/share/monolit
install -d "$to/tools" "$1/usr/bin" "$1/usr/share/licenses/monolit"
cp -r apps assets bin components hypr i18n logic services surfaces systemd theme widgets install.sh lock.qml shell.qml "$to/"
for f in apps doctor playhead session uninstall update; do cp "tools/$f.sh" "$to/tools/"; done
cp tools/import-serpantinum.py "$to/tools/"
echo "v$2" > "$to/packaged"
ln -s /usr/share/monolit/bin/monolit "$1/usr/bin/monolit"
install -m644 LICENSE assets/fonts/LICENSE-Phosphor.txt assets/fonts/OFL-SofiaSans.txt "$1/usr/share/licenses/monolit/"
chmod -R u=rwX,go=rX "$1/usr"
