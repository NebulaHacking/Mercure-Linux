#!/usr/bin/env bash
# shellcheck disable=SC2034
iso_name="mercure"
iso_label="MERCURE_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="Mercure Linux"
iso_application="Mercure Linux live"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="mercure"
bootmodes=('bios.syslinux' 'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
# zstd : un peu plus gros que xz, mais bien plus rapide à lire au démarrage
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/etc/sudoers.d"]="0:0:750"
  ["/etc/sudoers.d/10-live"]="0:0:440"
  ["/usr/local/bin/mercure"]="0:0:755"
  ["/usr/local/bin/mercure-hub"]="0:0:755"
  ["/usr/local/bin/mercure-greeter"]="0:0:755"
  ["/usr/local/bin/mercure-demarrage"]="0:0:755"
  ["/usr/local/bin/mercure-installer"]="0:0:755"
)
