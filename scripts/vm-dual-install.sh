#!/usr/bin/env bash
# TEST. Installe Mercure à la souris dans « Mercure Dual », sur le 2e disque. Argument « chiffre » : disque chiffré. « cote » : à côté d'une partition existante (faux-ntfs.sh).
# Le mot de passe de test (compte et disque) est dans build/test-compte.txt.
cd "$(dirname "$0")/.." || exit 1
export VM="Mercure Dual"; source scripts/vm-keys.sh
[ -s build/test-compte.txt ] || python -c "import random;print(''.join(random.SystemRandom().choice('abcdefghijklmnopqrstuvwx') for _ in range(14)))" > build/test-compte.txt
P=$(tr -d '\r\n' < build/test-compte.txt); t(){ "$V" controlvm "$vm" keyboardputstring "$1"; sleep .8; }
m(){ bash scripts/mouse.sh "$@" >/dev/null; }
m "877 1033 l 8 m1" "1346 987 l 2 m1" "1346 987 l 2 m1" "1346 987 l 4 m1" "1090 138 l 1 m1"
k e0 50 e0 d0; sleep .5; k 1c 9c; sleep 2.5; m "629 189 l 2 m1"
[ "$1" = cote ] && m "1100 836 l 2 m1"   # réduit la partition cliquée de moitié
if [ "$1" = chiffre ]; then m "629 800 l 1.5 m1" "880 803 l .5 m1"; t "$P"; m "1113 803 l .5 m1"; t "$P"; fi
shot i1; m "1346 987 l 3 m1" "718 166 l .5 m1"; t robert
m "718 376 l .5 m1"; t "$P"; m "924 376 l .5 m1"; t "$P"; shot i2
m "1346 987 l 3 i3" "1346 987 l 2 m1"; k 1c 9c; sleep 2; shot i4; sheet install i1 i2 i3 i4
