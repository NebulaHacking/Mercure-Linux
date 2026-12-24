#!/usr/bin/env bash
# TEST SEULEMENT. Disque de 60 Go qui ressemble à un PC sous Kali : partition EFI avec un vrai GRUB, et une racine ext4 avec des fichiers.
# Son GRUB affiche « FAUX KALI LANCE » : on voit tout de suite s'il a bien été lancé.
set -euo pipefail
pacman -S --needed --noconfirm grub >/dev/null 2>&1
img=/var/tmp/faux-kali.raw; rm -f $img; truncate -s 60G $img
printf 'label: gpt\nsize=512M, type=uefi\ntype=linux, name="kali"\n' | sfdisk -q $img
l=$(losetup -Pf --show $img); trap 'losetup -d $l' EXIT
mkfs.fat -F32 ${l}p1 >/dev/null; mkfs.ext4 -q -L kali ${l}p2
m=$(mktemp -d); mount ${l}p1 $m; mkdir -p $m/EFI/kali
printf 'set color_normal=white/blue\nset menu_color_normal=white/blue\nset timeout=-1\nmenuentry "FAUX KALI LANCE" { true }\n' > /var/tmp/grub-test.cfg
grub-mkstandalone -O x86_64-efi -o $m/EFI/kali/grubx64.efi boot/grub/grub.cfg=/var/tmp/grub-test.cfg
umount $m; mount ${l}p2 $m; mkdir -p $m/{etc,home/kali,boot/grub}
printf 'PRETTY_NAME="Kali GNU/Linux Rolling"\nNAME="Kali GNU/Linux"\nID=kali\nID_LIKE=debian\n' > $m/etc/os-release
for i in 1 2 3 4; do dd if=/dev/urandom of="$m/home/kali/fichier $i.bin" bs=1M count=150 status=none; done
(cd $m/home/kali; sha256sum *.bin > sommes.txt); umount $m; sync
qemu-img convert -O vdi $img "/mnt/g/Mercure Linux/build/kali.vdi"
