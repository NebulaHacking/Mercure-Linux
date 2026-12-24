export XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus
notify-send -a "Mises à jour" -i system-software-update "12 mises à jour prêtes" "Un instantané sera créé avant l'installation." -A maj="Installer" -A plus="Plus tard" >/dev/null 2>&1 &
sleep .3; notify-send -a Firefox -i firefox "Téléchargement terminé" "rapport-final.pdf"; notify-send -u critical -a Système -i battery-caution "Batterie faible" "Il reste 6 %."
sleep .4
