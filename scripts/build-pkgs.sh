#!/usr/bin/env bash
# build-pkgs.sh [nom…] : construit les paquets de Mercure (pkgs/*, tous par défaut) dans un dépôt local que build-iso.sh utilise. À lancer en root dans "mercure-build".
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"; depot=/var/lib/mercure-depot
id paquets >/dev/null 2>&1 || useradd -r -m paquets
mkdir -p "$depot"
export MERCURE_RACINE="$root"
[ $# -gt 0 ] || set -- $(cd "$root/pkgs"; ls -d */ | tr -d /)
for n in "$@"; do
  p="$root/pkgs/$n"; w=/var/tmp/pkg-$n; mkdir -p "$w"; rm -f "$w"/*.pkg.tar.zst; cp "$p"/* "$w/"; chown -R paquets "$w"
  nom=$(source "$w/PKGBUILD"; echo "$pkgname"); sans=
  # Un paquet « any » n'est que des fichiers : inutile d'installer ce dont il dépend pour le construire
  if grep -q '^arch=(any)' "$w/PKGBUILD"; then sans=--nodeps
  else ( source "$w/PKGBUILD"; pacman -Syu --noconfirm --needed base-devel "${depends[@]}" "${makedepends[@]}" >/var/tmp/pkg-$n.deps.log 2>&1 ); fi
  ( cd "$w"; runuser -u paquets -- env MERCURE_RACINE="$root" MERCURE_VERSION="${MERCURE_VERSION:-}" MAKEFLAGS=-j12 PKGEXT=.pkg.tar.zst makepkg -f --noconfirm $sans )
  rm -f "$depot/$nom"-[0-9]*; cp "$w"/*.pkg.tar.zst "$depot/"
done
rm -f "$depot"/*-debug-*; cd "$depot"; rm -f mercure.db* mercure.files*; repo-add -q mercure.db.tar.gz ./*.pkg.tar.zst; ls -lh "$depot"
