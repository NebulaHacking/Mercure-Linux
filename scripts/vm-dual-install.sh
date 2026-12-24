#!/usr/bin/env bash
# TEST. Installe Mercure à la souris dans « Mercure Dual ». Premier argument : ligne choisie dans « Partitions » (cote, effacer, libre : essai raté à supprimer puis espace libre).
# S'arrête au résumé, sauf avec « go » en 2e argument. Le mot de passe de test est dans build/test-compte.txt.
cd "$(dirname "$0")/.." || exit 1
export VM="Mercure Dual"; source scripts/vm-keys.sh
[ -s build/test-compte.txt ] || python -c "import random;print(''.join(random.SystemRandom().choice('abcdefghijklmnopqrstuvwx') for _ in range(14)))" > build/test-compte.txt
P=$(tr -d '\r\n' < build/test-compte.txt); t(){ "$V" controlvm "$vm" keyboardputstring "$1"; sleep .8; }
m(){ bash scripts/mouse.sh "$@" >/dev/null; }
m "960 500 l 1 m1"; m "877 1033 l 9 i0"; [ "$1" = libre ] && m "1112 681 l 10 m1"
m "1346 987 l 2 m1" "1346 987 l 2 m1" "1346 987 l 5 m1"
case "$1" in cote) m "629 189 l 2 m1" "1100 836 l 2 i1" ;; libre) m "629 243 l 2 m1" "1330 816 l 2 i1" ;; effacer) m "629 297 l 2 i1" ;; esac
m "1346 987 l 3 i2"
m "1346 987 l 3 m1" "718 166 l .5 m1"; t robert; m "718 376 l .5 m1"; t "$P"; m "924 376 l .5 m1"; t "$P"
m "1346 987 l 3 i3"; [ "$2" = go ] && { m "1346 987 l 2 m1"; k 1c 9c; sleep 2; }
shot i4; sheet install i1 i2 i3 i4
