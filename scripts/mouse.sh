#!/usr/bin/env bash
# mouse.sh "x y bouton attente nom"... puis récupère les captures
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'; cd "/g/Mercure Linux"
G=(timeout 40 "/c/Program Files/Oracle/VirtualBox/VBoxManage.exe" guestcontrol "${VM:-Mercure Tests}" --username "${VMU:-mercure}" --password "${VMPW:-}")
"${G[@]}" copyto --target-directory /tmp/ 'G:\Mercure Linux\scripts\mouse.py'
q=""; for a in "$@"; do q="$q '$a'"; done
"${G[@]}" run --exe /usr/bin/bash -- -c "sudo python /tmp/mouse.py $q; sudo chmod a+r /tmp/*.png"
for a in "$@"; do n=${a##* }; [ "$n" = - ] || "${G[@]}" copyfrom --target-directory 'G:\Mercure Linux\build\' "/tmp/$n.png"; done
