#!/bin/bash
# Lancé par Calamares dans la session live : copie le système dans $1.
# Depuis une clé USB, archiso copie l'image en mémoire puis libère la clé : on lit donc l'image déjà montée, où qu'elle soit.
set -euo pipefail
image=$(findmnt -nro SOURCE /run/archiso/airootfs)
[ -b "$image" ] || { echo "Image du système introuvable ($image)"; exit 1; }
exec unsquashfs -f -q -n -xattrs-exclude '^trusted.overlay' -d "$1" -excludes "$image" boot efi proc sys dev run
