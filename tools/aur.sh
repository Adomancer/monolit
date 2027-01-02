#!/usr/bin/env bash
# Gets the AUR package ready for a release that is on GitHub: version, sum and .SRCINFO. Uploads nothing.
# Usage: tools/aur.sh VERSION [TARBALL]     Needs makepkg, or podman or docker to borrow it from Arch.
set -eu
cd "$(dirname "$0")/../packaging/aur"; v=${1#v}; t=$(mktemp); trap 'rm -f "$t" .SRCINFO.new' EXIT
if [ "${2:-}" ]; then cp "$2" "$t"; else curl -fsSL -o "$t" "https://github.com/Adomancer/monolit/archive/refs/tags/v$v.tar.gz"; fi
sed -i "s/^pkgver=.*/pkgver=$v/; s/^pkgrel=.*/pkgrel=1/; s/^sha256sums=.*/sha256sums=($(sha256sum < "$t" | cut -d' ' -f1))/" PKGBUILD
if command -v makepkg > /dev/null; then makepkg --printsrcinfo > .SRCINFO.new
else
    box=$(command -v podman || command -v docker)
    tar -c PKGBUILD monolit.install | "$box" run --rm -i docker.io/library/archlinux:latest bash -c 'useradd -m b; cd /home/b; tar -x --no-same-owner; su b -c "makepkg --printsrcinfo"' > .SRCINFO.new
fi
mv .SRCINFO.new .SRCINFO; cat .SRCINFO
