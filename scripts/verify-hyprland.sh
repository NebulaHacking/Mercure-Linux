export LC_ALL=C
pacman -S --noconfirm --needed hyprland quickshell >/tmp/v.log 2>&1; echo "inst $?"
P="/mnt/g/Mercure Linux/profile/airootfs"
mkdir -p /usr/share/mercure && cp -r "$P/usr/share/mercure/." /usr/share/mercure/
id tester >/dev/null 2>&1 || useradd -m tester
cp "$P/etc/skel/.config/hypr/hyprland.lua" /home/tester/h.lua
for f in /home/tester/h.lua /usr/share/mercure/hypr/greeter.lua; do runuser -u tester -- env XDG_RUNTIME_DIR=/tmp timeout 20 Hyprland --verify-config -c $f 2>&1 | tail -4; done
