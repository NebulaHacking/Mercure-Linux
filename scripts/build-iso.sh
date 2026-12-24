#!/usr/bin/env bash
# Construit l'ISO Mercure. À lancer en root dans l'environnement "mercure-build".
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
work=/var/tmp/mercure-work profile=/var/tmp/mercure-profile
releng=/usr/share/archiso/configs/releng
rm -rf "$work" "$profile"
cp -r --no-preserve=all "$root/profile" "$profile"

# Éléments repris tels quels d'archiso
cp "$releng/pacman.conf" "$profile/"
sed -i 's/^#\?ParallelDownloads.*/ParallelDownloads = 12/' "$profile/pacman.conf"
etc="$profile/airootfs/etc"
# multilib : bibliothèques 32 bits, demandées par Steam
{ sed 's/^#Color/Color/' "$profile/pacman.conf"; printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n'; } > "$etc/pacman.conf"
# Nos paquets, pour la construction seulement
[ -e /var/lib/mercure-depot/mercure.db ] || { echo "ÉCHEC : lance d'abord scripts/build-pkgs.sh" >&2; exit 1; }
printf '\n[mercure]\nSigLevel = Optional TrustAll\nServer = file:///var/lib/mercure-depot\n' >> "$profile/pacman.conf"
# Les fichiers du paquet mercure-systeme arrivent par pacman, pas par copie : sinon les mises à jour les refuseraient
bash "$root/scripts/build-pkgs.sh" systeme
( source "$root/pkgs/systeme/PKGBUILD"; a="$profile/airootfs"; g="$(mktemp -d)"
  for f in $_live; do mkdir -p "$g/$(dirname "$f")"; mv "$a/$f" "$g/$f"; done
  for d in $_dossiers; do rm -r "${a:?}/$d"; done; cp -r "$g/." "$a/"; rm -r "$g" )
sed -i '\|"/usr/local/bin/|{/mercure-installer/!d}' "$profile/profiledef.sh"
# Mises à jour de Mercure : la dernière release GitHub. Les paquets ne sont pas signés, seul HTTPS les protège.
[ ! -s "$root/pkgs/adresse-depot" ] || printf '\n[mercure]\nSigLevel = Optional TrustAll\nServer = %s\n' "$(cat "$root/pkgs/adresse-depot")" >> "$etc/pacman.conf"
sys="$etc/systemd/system"
mkdir -p "$sys/multi-user.target.wants" "$sys/sysinit.target.wants" "$sys/bluetooth.target.wants"
cp "$releng"/airootfs/etc/pacman.d/hooks/*.hook "$etc/pacman.d/hooks/"
cp "$releng"/airootfs/etc/systemd/system/{pacman-init.service,etc-pacman.d-gnupg.mount} "$sys/"

# Liens symboliques et services (créés ici : NTFS les gère mal)
unit=/usr/lib/systemd/system
ln -s /usr/share/zoneinfo/Europe/Zurich "$etc/localtime"
ln -s "$unit/greetd.service"            "$sys/display-manager.service"
ln -s "$unit/NetworkManager.service"    "$sys/multi-user.target.wants/"
ln -s "$unit/NetworkManager-dispatcher.service" "$sys/dbus-org.freedesktop.nm-dispatcher.service"
ln -s "$unit/nftables.service"          "$sys/multi-user.target.wants/"
ln -s "$unit/vboxservice.service"       "$sys/multi-user.target.wants/"
ln -s ../pacman-init.service            "$sys/multi-user.target.wants/"
ln -s "$unit/bluetooth.service"         "$sys/bluetooth.target.wants/"
ln -s "$unit/bluetooth.service"         "$sys/dbus-org.bluez.service"
ln -s /dev/null                           "$sys/systemd-firstboot.service"   # aucune question au démarrage
ln -s /dev/null                           "$sys/ldconfig.service"            # déjà fait par pacman, coûte 8 s
ln -s "$unit/systemd-timesyncd.service" "$sys/sysinit.target.wants/"

# L'ISO est écrite à part : l'ancienne peut être ouverte dans une VM, et Windows refuse alors de la remplacer.
out=/var/tmp/mercure-out; rm -rf "$out"; mkdir -p "$out"
mkarchiso -v -w "$work" -o "$out" "$profile"
neuve="$(ls "$out"/mercure-*.iso)" || { echo "ÉCHEC : mkarchiso n'a pas produit d'ISO" >&2; exit 1; }
nom="$(basename "$neuve")"
[ -e "$root/iso/$nom" ] && nom="${nom%-x86_64.iso}-$(date +%H%M)-x86_64.iso"
cp "$neuve" "$root/iso/$nom"
cd "$root/iso"
sha256sum "$nom" > "$nom.sha256"
rm -rf "$work" "$out"
ls -lh "$nom"
