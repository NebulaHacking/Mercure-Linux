#!/usr/bin/env bash
# Construit les paquets de Mercure (pkgs/*) dans un dépôt local que build-iso.sh utilise. À lancer en root dans "mercure-build".
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"; depot=/var/lib/mercure-depot
id paquets >/dev/null 2>&1 || useradd -r -m paquets
mkdir -p "$depot"
for p in "$root"/pkgs/*/; do
  n=$(basename "$p"); w=/var/tmp/pkg-$n; mkdir -p "$w"; cp "$p"/* "$w/"; chown -R paquets "$w"
  ( source "$w/PKGBUILD"; pacman -Syu --noconfirm --needed base-devel "${depends[@]}" "${makedepends[@]}" >/var/tmp/pkg-$n.deps.log 2>&1 )
  ( cd "$w"; runuser -u paquets -- env MAKEFLAGS=-j12 PKGEXT=.pkg.tar.zst makepkg -f --noconfirm )
  cp "$w"/*.pkg.tar.zst "$depot/"
done
rm -f "$depot"/*-debug-*; cd "$depot"; rm -f mercure.db* mercure.files*; repo-add -q mercure.db.tar.gz ./*.pkg.tar.zst; ls -lh "$depot"
