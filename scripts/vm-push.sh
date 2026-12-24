#!/usr/bin/env bash
# Envoie le profil dans la VM en marche et relance le shell, sans reconstruire l'ISO.
cd "$(dirname "$0")/.." || exit 1
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'
tar -C profile/airootfs -czf build/push.tgz etc/xdg etc/skel etc/firefox etc/polkit-1 etc/greetd usr
timeout 40 "/c/Program Files/Oracle/VirtualBox/VBoxManage.exe" guestcontrol "${VM:-Mercure Tests}" --username mercure --password "${VMPW:-}" copyto --target-directory /tmp/ 'G:\Mercure Linux\build\push.tgz'
cat > build/push-in.sh <<'IN'
sudo tar -C / --no-same-owner --no-same-permissions -xzf /tmp/push.tgz; sudo chmod -R a+rX,go-w /etc/greetd /etc/xdg /etc/skel /etc/firefox /etc/polkit-1 /usr/share/mercure /usr/share/polkit-1/actions
sudo glib-compile-schemas /usr/share/glib-2.0/schemas; cp -r /etc/skel/. ~/
export XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus HYPRLAND_INSTANCE_SIGNATURE=$(ls -t /run/user/1000/hypr | head -1)
pkill -x qs; pkill mako; hyprctl reload
systemctl --user daemon-reload; systemctl --user set-environment LIBGL_ALWAYS_SOFTWARE=1 QT_QPA_PLATFORMTHEME=xdgdesktopportal QT_QUICK_BACKEND=software
systemctl --user restart mercure-shell; sleep 3
journalctl --user-unit mercure-shell _SYSTEMD_USER_UNIT=mercure-shell.service --since -4s -o cat --no-pager 2>/dev/null || sudo journalctl _SYSTEMD_USER_UNIT=mercure-shell.service --since -4s -o cat --no-pager
IN
bash scripts/vm-run.sh build/push-in.sh
