#!/usr/bin/env bash
# TEST SEULEMENT. Disque GPT de 60 Go, une seule partition NTFS avec des fichiers : pour tester « Installer à côté ».
set -euo pipefail
img=/var/tmp/faux-ntfs.raw; rm -f $img; truncate -s 60G $img
printf 'label: gpt\ntype=EBD0A0A2-B9E5-4433-87C0-68B6B72699C7, name="Donnees"\n' | sfdisk -q $img
l=$(losetup -Pf --show $img); trap 'losetup -d $l' EXIT
mkfs.ntfs -Q -L Donnees ${l}p1 >/dev/null 2>&1; m=$(mktemp -d); mount -t ntfs-3g ${l}p1 $m
for i in 1 2 3 4 5 6; do head -c 150M /dev/urandom > "$m/fichier $i.bin"; done
( cd $m; sha256sum fichier*.bin > sommes.txt ); umount $m; sync
qemu-img convert -O vdi $img "/mnt/g/Mercure Linux/build/ntfs.vdi" 2>/dev/null || cp --sparse=always $img "/mnt/g/Mercure Linux/build/faux-ntfs.raw"
