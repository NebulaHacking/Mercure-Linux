#!/bin/bash
# Lancé par Calamares dans le système copié. « preparer » : avant la création du compte. « finir » : à la fin.
set -euo pipefail
export LC_ALL=C.UTF-8
case "$1" in
preparer)
  # Tout ce qui n'a de sens qu'en session live
  userdel -rf mercure 2>/dev/null || true
  groupdel mercure 2>/dev/null || true
  rm -f /etc/sudoers.d/10-live /etc/polkit-1/rules.d/10-live.rules /etc/mkinitcpio.conf.d/archiso.conf \
    /etc/systemd/journald.conf.d/volatile-storage.conf /usr/local/share/applications/mercure-installer.desktop \
    /etc/systemd/system/{pacman-init.service,etc-pacman.d-gnupg.mount,multi-user.target.wants/pacman-init.service}
  printf '[terminal]\nvt = 1\n\n[default_session]\ncommand = "mercure-greeter"\nuser = "greeter"\n' > /etc/greetd/config.toml
  ;;
finir)
  install -Dm644 /usr/share/mercure/installation/mkinitcpio.conf /etc/mkinitcpio.conf.d/mercure.conf
  # Sans chiffrement, ce module afficherait une erreur à chaque démarrage
  [[ $(findmnt -no SOURCE /) == /dev/mapper/* ]] || sed -i 's/ encrypt / /' /etc/mkinitcpio.conf.d/mercure.conf
  printf '%%wheel ALL=(ALL:ALL) ALL\n' > /etc/sudoers.d/10-mercure; chmod 440 /etc/sudoers.d/10-mercure
  # Outils de l'ISO et de l'installateur
  rm -rf /etc/pacman.d/gnupg; pacman-key --init >/dev/null 2>&1; pacman-key --populate >/dev/null 2>&1
  outils="mercure-calamares os-prober mkinitcpio-archiso syslinux"
  [ "$(systemd-detect-virt || true)" = oracle ] || outils="$outils virtualbox-guest-utils"
  [[ "$outils" == *virtualbox* ]] && rm -f /etc/systemd/system/multi-user.target.wants/vboxservice.service
  pacman -Rns --noconfirm $outils
  rm -rf /etc/calamares /usr/local/bin/mercure-installer /version
  # Noyaux : l'ISO ne garde pas leurs images dans /boot
  for p in /usr/lib/modules/*/pkgbase; do
    n=$(<"$p"); cp "${p%pkgbase}vmlinuz" "/boot/vmlinuz-$n"
    printf "ALL_kver='/boot/vmlinuz-%s'\nPRESETS=('default')\ndefault_image='/boot/initramfs-%s.img'\n" "$n" "$n" > "/etc/mkinitcpio.d/$n.preset"
  done
  mkinitcpio -P
  # Instantanés
  cp /usr/share/snapper/config-templates/default /etc/snapper/configs/root
  sed -i 's/^TIMELINE_CREATE=.*/TIMELINE_CREATE="no"/; s/^NUMBER_LIMIT=.*/NUMBER_LIMIT="20"/; s/^NUMBER_LIMIT_IMPORTANT=.*/NUMBER_LIMIT_IMPORTANT="5"/' /etc/snapper/configs/root
  sed -i 's/^SNAPPER_CONFIGS=.*/SNAPPER_CONFIGS="root"/' /etc/conf.d/snapper
  chmod 750 /.snapshots
  systemctl enable -q snapper-cleanup.timer fstrim.timer
  /usr/local/bin/mercure-demarrage installer $([ "${2:-}" != apres ] || echo apres)
  snapper --no-dbus create -d "Mercure tout neuf" -u important=yes
  /usr/local/bin/mercure-demarrage menu
  rm -rf /usr/share/mercure/installation
  ;;
esac
