#!/bin/bash
# Partitions laissées par une installation de Mercure qui a échoué. Sans argument : les affiche. « effacer » : les supprime.
# Une installation est finie quand installer.sh a retiré son propre dossier : dans le doute (chiffrée, illisible), on n'y touche pas.
set -euo pipefail
export LC_ALL=C.UTF-8
m=$(mktemp -d); trap 'umount -q "$m" || true; rmdir "$m"' EXIT
inachevee() {
  local r=1
  mount -o ro,subvolid=5 "$1" "$m" 2>/dev/null || return 1
  { [ ! -e "$m/@/usr/bin/pacman" ] || [ -d "$m/@/usr/share/mercure/installation" ]; } && r=0
  umount "$m"; return $r
}
while read -r racine; do
  [ "$(blkid -s PARTLABEL -o value "$racine")" = mercure ] && ! findmnt -n "$racine" >/dev/null || continue
  disque=/dev/$(lsblk -ndo PKNAME "$racine"); n=$(cat "/sys/class/block/${racine#/dev/}/partition")
  amorce=$(lsblk -nrpo NAME,PARTN "$disque" | awk -v n=$((n - 1)) '$2 == n {print $1}')
  [ -n "$amorce" ] && [ "$(blkid -s PARTLABEL -o value "$amorce")" = MERCUREBOOT ] && ! findmnt -n "$amorce" >/dev/null || continue
  inachevee "$racine" || continue
  if [ "${1:-}" = effacer ]; then
    wipefs -qa "$racine" "$amorce"; sfdisk -q --delete "$disque" "$n" "$((n - 1))"; udevadm settle
  else
    echo "$(lsblk -dnbo SIZE "$racine" "$amorce" | awk '{s += $1} END {printf "%d Go", s / 1e9}') sur $disque"
  fi
done < <(blkid -t TYPE=btrfs -o device)
