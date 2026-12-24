#!/usr/bin/env bash
# TEST. Attend le menu Limine de « Mercure Dual », tape les touches données (bas, entree, droite), puis capture.
cd "$(dirname "$0")/.." || exit 1
export VM="Mercure Dual"; source scripts/vm-keys.sh
for i in $(seq 50); do shot q 2>/dev/null; r=$(python -c "
from PIL import Image, ImageStat
m=Image.open('G:/Mercure Linux/build/q.png').convert('RGB'); s=ImageStat.Stat(m).mean; print(int(m.size==(1024,768) and s[0]>40))"); [ "$r" = 1 ] && break; sleep .3; done
for x in "$@"; do case $x in bas) k e0 50 e0 d0;; entree) k 1c 9c;; droite) k e0 4d e0 cd;; esac; sleep .4; shot menu 2>/dev/null; done
