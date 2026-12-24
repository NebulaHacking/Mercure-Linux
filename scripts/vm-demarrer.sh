#!/usr/bin/env bash
# TEST. Démarre « Mercure Dual ». Après un arrêt, son VBoxHeadless reste parfois bloqué : on arrête seulement celui de cette VM.
cd "$(dirname "$0")/.." || exit 1
export VM="Mercure Dual"; source scripts/vm-keys.sh
"$V" startvm "$vm" --type headless 2>&1 | grep -q success && exit 0
powershell.exe -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='VBoxHeadless.exe'\" | Where-Object { \$_.CommandLine -like '*Mercure Dual*' } | ForEach-Object { Stop-Process -Id \$_.ProcessId -Force }"
sleep 2; "$V" modifynvram "$vm" inituefivarstore; "$V" startvm "$vm" --type headless | tail -1
