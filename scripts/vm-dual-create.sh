#!/usr/bin/env bash
# Crée la VM « Mercure Dual » : disque 1 = faux Windows (scripts/faux-windows.sh), disque 2 = vide. Démarre sur la dernière ISO.
cd "$(dirname "$0")/.." || exit 1
export VM="Mercure Dual"; source scripts/vm-keys.sh
b='G:\Mercure Linux\vm\Mercure Dual'; iso="G:\\Mercure Linux\\iso\\$(basename "$(ls -t iso/*.iso | head -1)")"
"$V" list vms | grep -q "\"$vm\"" && { echo "La VM existe déjà."; exit 1; }
"$V" createvm --name "$vm" --ostype ArchLinux_64 --basefolder 'G:\Mercure Linux\vm' --register | tail -1
"$V" modifyvm "$vm" --memory 6144 --vram 256 --cpus 4 --firmware efi --rtcuseutc on --graphicscontroller vmsvga --accelerate3d on --nic1 nat --audio-enabled off --usb-ohci on --boot1 dvd --boot2 disk
"$V" convertfromraw 'G:\Mercure Linux\build\faux-windows.raw' "$b\\windows.vdi" 2>&1 | tail -1
"$V" createmedium disk --filename "$b\\mercure.vdi" --size 40960 2>/dev/null | tail -1
"$V" storagectl "$vm" --name SATA --add sata --controller IntelAhci --portcount 3
"$V" storageattach "$vm" --storagectl SATA --port 0 --device 0 --type hdd --medium "$b\\windows.vdi"
"$V" storageattach "$vm" --storagectl SATA --port 1 --device 0 --type hdd --medium "$b\\mercure.vdi"
"$V" storageattach "$vm" --storagectl SATA --port 2 --device 0 --type dvddrive --medium "$iso"
"$V" startvm "$vm" --type headless | tail -1
