#!/usr/bin/env bash
# TEST SEULEMENT, dans la VM : quatre antennes simulées, dont trois points d'accès.
# wlan0 = la carte du « PC ». Mot de passe des réseaux protégés : brume2026
set -e
[ "$(systemd-detect-virt)" = oracle ] || { echo "Refus : pas une VM VirtualBox."; exit 1; }
[ "$(id -u)" = 0 ] || exec sudo bash "$0"
command -v hostapd dnsmasq >/dev/null || pacman -Sy --noconfirm --needed hostapd dnsmasq >/dev/null
mkdir -p /run/NetworkManager/conf.d; printf '[keyfile]\nunmanaged-devices=interface-name:wlan1;interface-name:wlan2;interface-name:wlan3\n' > /run/NetworkManager/conf.d/essai.conf
nmcli general reload; modprobe mac80211_hwsim radios=4; sleep 1
d=/run/essai-wifi; mkdir -p $d
ap() { # interface ssid réseau lignes
  printf "interface=$1\nssid=$2\nchannel=$3\nhw_mode=g\n$5" > $d/$1.conf
  nmcli device set $1 managed no 2>/dev/null || true
  ip link set $1 up; ip addr replace 10.77.$4.1/24 dev $1
  systemd-run -q --unit=ap-$1 hostapd $d/$1.conf
  systemd-run -q --unit=dhcp-$1 dnsmasq -k --port=0 --bind-interfaces --interface=$1 --dhcp-range=10.77.$4.10,10.77.$4.50,1h --dhcp-option=3 --dhcp-leasefile=$d/$1.leases
}
ap wlan1 "Brume Maison" 1 1 "wpa=2\nwpa_key_mgmt=WPA-PSK\nrsn_pairwise=CCMP\nwpa_passphrase=brume2026\n"
ap wlan2 "Gare Wi-Fi" 6 2 ""
ap wlan3 "Atelier WPA3" 11 3 "wpa=2\nwpa_key_mgmt=SAE\nrsn_pairwise=CCMP\nieee80211w=2\nsae_password=brume2026\n"
nft insert rule inet mercure input iifname "wlan*" udp dport 67 accept   # le pare-feu bloquerait le DHCP des faux points d'accès
sleep 2; systemctl is-active ap-wlan{1,2,3} dhcp-wlan{1,2,3} | xargs
nmcli -t -f DEVICE,TYPE,STATE device
