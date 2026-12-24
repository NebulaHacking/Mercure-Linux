#!/usr/bin/env bash
# TEST SEULEMENT. Copie la session live sur le disque de la VM (Btrfs, Snapper, systemd-boot).
# S'exécute dans la VM. L'installateur de Mercure sera Calamares.
set -euo pipefail
[ "$(systemd-detect-virt)" = oracle ] && [ -d /run/archiso ] || { echo "Refus : pas la VM de test en session live."; exit 1; }
[ "$(cat /sys/block/sda/device/model | xargs)" = "VBOX HARDDISK" ] || { echo "Refus : disque inattendu."; exit 1; }
[ "$(id -u)" = 0 ] || { echo "root requis"; exit 1; }
umount -R /mnt 2>/dev/null || true
printf 'label: gpt\nsize=1G, type=uefi\ntype=linux\n' | sfdisk -q --wipe always --wipe-partitions always /dev/sda
udevadm settle
mkfs.fat -F32 -n MERCURE_EFI /dev/sda1 >/dev/null; mkfs.btrfs -qf -L mercure /dev/sda2
mount /dev/sda2 /mnt; for v in @ @home @log @pkg @snapshots; do btrfs -q subvolume create /mnt/$v; done; umount /mnt
o=noatime,compress=zstd:1
mount -o $o,subvol=@ /dev/sda2 /mnt
mkdir -p /mnt/{boot,home,var/log,var/cache/pacman/pkg,.snapshots}
mount -o $o,subvol=@home /dev/sda2 /mnt/home; mount -o $o,subvol=@log /dev/sda2 /mnt/var/log
mount -o $o,subvol=@pkg /dev/sda2 /mnt/var/cache/pacman/pkg; mount -o $o,subvol=@snapshots /dev/sda2 /mnt/.snapshots
mount -o umask=0077 /dev/sda1 /mnt/boot
cp -a /run/archiso/airootfs/. /mnt/
u=$(blkid -s UUID -o value /dev/sda2) e=$(blkid -s UUID -o value /dev/sda1)
{ for x in "/ @" "/home @home" "/var/log @log" "/var/cache/pacman/pkg @pkg" "/.snapshots @snapshots"; do set -- $x; echo "UUID=$u $1 btrfs $o,subvol=$2 0 0"; done
  echo "UUID=$e /boot vfat umask=0077 0 2"; } > /mnt/etc/fstab
# Ce qui n'a de sens qu'en session live
rm -f /mnt/etc/mkinitcpio.conf.d/archiso.conf /mnt/etc/systemd/journald.conf.d/volatile-storage.conf \
  /mnt/etc/systemd/system/{pacman-init.service,etc-pacman.d-gnupg.mount,multi-user.target.wants/pacman-init.service}
cp /mnt/usr/share/snapper/config-templates/default /mnt/etc/snapper/configs/root
sed -i 's/^SNAPPER_CONFIGS=.*/SNAPPER_CONFIGS="root"/' /mnt/etc/conf.d/snapper
sed -i 's/^TIMELINE_CREATE=.*/TIMELINE_CREATE="no"/' /mnt/etc/snapper/configs/root
rm -f /mnt/etc/machine-id; systemd-machine-id-setup --root=/mnt >/dev/null
for d in dev proc sys run; do mount --rbind /$d /mnt/$d; mount --make-rslave /mnt/$d; done
cp /mnt/usr/lib/modules/*/vmlinuz /mnt/boot/vmlinuz-linux-zen
printf "ALL_kver='/boot/vmlinuz-linux-zen'\nPRESETS=('default')\ndefault_image='/boot/initramfs-linux-zen.img'\n" > /mnt/etc/mkinitcpio.d/linux-zen.preset
chroot /mnt /bin/bash -c 'mkinitcpio -P; bootctl install -q; pacman-key --init; pacman-key --populate' 2>&1 | grep -iE 'error|fail|created|successful' || true
printf 'default mercure.conf\ntimeout 1\n' > /mnt/boot/loader/loader.conf
printf 'title Mercure Linux\nlinux /vmlinuz-linux-zen\ninitrd /initramfs-linux-zen.img\noptions root=UUID=%s rootflags=subvol=@ rw quiet\n' "$u" > /mnt/boot/loader/entries/mercure.conf
ls -la /mnt/boot; sync; echo INSTALLATION_OK
