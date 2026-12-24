#!/usr/bin/env bash
# vm-run.sh fichier : exécute un script dans la VM de test (session live, mot de passe vide)
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'
timeout "${VMT:-40}" "/c/Program Files/Oracle/VirtualBox/VBoxManage.exe" guestcontrol "${VM:-Mercure Tests}" --username "${VMU:-mercure}" --password "${VMPW:-}" run --exe /usr/bin/bash -- -c "$(cat "$1")"
