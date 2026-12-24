#!/usr/bin/env bash
# TEST SEULEMENT. Fabrique une image disque qui ressemble à un disque Windows, pour tester le dual boot.
# Son « chargeur Windows » affiche un menu rouge : on voit tout de suite s'il a bien été lancé.
set -euo pipefail
img=/var/tmp/faux-windows.raw; rm -f $img; truncate -s 12G $img
printf 'label: gpt\nsize=100M, type=uefi, name="EFI system partition"\nsize=16M, type=E3C9E316-0B5C-4DB8-817D-F92DF00215AE, name="Microsoft reserved partition"\ntype=EBD0A0A2-B9E5-4433-87C0-68B6B72699C7, name="Basic data partition"\n' | sfdisk -q $img
l=$(losetup -Pf --show $img); trap 'losetup -d $l' EXIT
mkfs.fat -F32 -n SYSTEM ${l}p1 >/dev/null; mkfs.ntfs -Q -L Windows ${l}p3 >/dev/null
m=$(mktemp -d); mount ${l}p1 $m; mkdir -p $m/EFI/{Microsoft/Boot,Boot}
cp /usr/share/limine/BOOTX64.EFI $m/EFI/Microsoft/Boot/bootmgfw.efi; cp /usr/share/limine/BOOTX64.EFI $m/EFI/Boot/bootx64.efi
printf 'timeout: no\nterm_background: 00600000\ninterface_branding: FAUX WINDOWS LANCE\n/Windows de test\n    protocol: efi\n    path: boot():/rien.efi\n' | tee $m/EFI/Microsoft/Boot/limine.conf > $m/EFI/Boot/limine.conf
umount $m; mount -t ntfs-3g ${l}p3 $m; mkdir -p $m/Windows/System32 $m/Users/Test/Documents; echo "Ne pas perdre" > $m/Users/Test/Documents/important.txt; umount $m; sync
sfdisk -d $l | sha256sum
cp --sparse=always $img "/mnt/g/Mercure Linux/build/faux-windows.raw"
