#!/usr/bin/env bash
# Prépare l'environnement de compilation Arch (WSL "mercure-build").
set -euo pipefail
sed -i 's/^#\?ParallelDownloads.*/ParallelDownloads = 12/' /etc/pacman.conf
pacman-key --init
pacman-key --populate archlinux
pacman -Sy --noconfirm --needed archlinux-keyring
pacman -Su --noconfirm --needed archiso git
