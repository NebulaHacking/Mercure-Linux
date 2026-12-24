#!/usr/bin/env bash
# Crée la VM « Mercure Tests » et y installe la dernière ISO. La VM « Mercure Linux » n'est pas touchée.
cd "$(dirname "$0")/.." || exit 1
export VM="Mercure Tests"; source scripts/vm-keys.sh
iso="$(ls -t iso/*.iso | head -1)"; iso="G:\\Mercure Linux\\iso\\$(basename "$iso")"; disk='G:\Mercure Linux\vm\Mercure Tests\tests.vdi'
R(){ bash scripts/vm-run.sh "$1" 2>/dev/null; }
up(){ s=$SECONDS; until R <(echo 'pgrep -x qs') >/dev/null; do sleep 2; [ $((SECONDS-s)) -gt 100 ] && break; done; }
C(){ (export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'; "$V" guestcontrol "$vm" --username mercure --password "" copyto --target-directory /tmp/ "$1"); }
"$V" list vms | grep -q "\"$vm\"" && { echo "La VM existe déjà."; exit 1; }
"$V" createvm --name "$vm" --ostype ArchLinux_64 --basefolder 'G:\Mercure Linux\vm' --register | tail -1
"$V" modifyvm "$vm" --memory 6144 --vram 256 --cpus 4 --firmware efi --rtcuseutc on --graphicscontroller vmsvga --accelerate3d on --nic1 nat --audio-enabled on --audio-out on --usb-ohci on --boot1 disk --boot2 dvd
"$V" createmedium disk --filename "$disk" --size 40960 2>/dev/null | tail -1
"$V" storagectl "$vm" --name SATA --add sata --controller IntelAhci --portcount 2
"$V" storageattach "$vm" --storagectl SATA --port 0 --device 0 --type hdd --medium "$disk"
"$V" storageattach "$vm" --storagectl SATA --port 1 --device 0 --type dvddrive --medium "$iso"
"$V" startvm "$vm" --type headless | tail -1; "$V" showvminfo "$vm" --machinereadable | grep -q 'VMState="running"' || { echo "La VM ne démarre pas : un ancien VBoxHeadless est peut-être resté ouvert."; exit 1; }
up; C 'G:\Mercure Linux\scripts\vm-install.sh'
R <(echo 'sudo systemd-run -q --unit=inst --setenv=HOME=/root bash -c "bash /tmp/vm-install.sh > /tmp/inst.log 2>&1; chmod a+r /tmp/inst.log"')
for i in $(seq 50); do sleep 6; o=$(R <(echo 'tail -1 /tmp/inst.log; systemctl is-active inst')); grep -qE '^(inactive|failed)' <<< "$o" && break; done; echo "$o"
grep -q INSTALLATION_OK <<< "$o" || exit 1
R <(echo 'sudo umount -R /mnt; sync; true'); "$V" controlvm "$vm" reset; sleep 12; up
R <(echo 'findmnt -no SOURCE /; systemctl is-system-running')
