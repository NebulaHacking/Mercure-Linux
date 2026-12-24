#!/usr/bin/env bash
# TEST. sudo sans question dans un Mercure installé par vm-dual-install.sh, pour vm-run.sh et mouse.sh.
# Ensuite : export VM="Mercure Dual" VMU=robert VMPW=$(cat build/test-compte.txt)
cd "$(dirname "$0")/.." || exit 1
export VM="Mercure Dual" VMU=robert VMPW=$(tr -d '\r\n' < build/test-compte.txt)
bash scripts/vm-run.sh <(echo "echo '$VMPW' | sudo -S -p '' sh -c 'echo \"robert ALL=(ALL) NOPASSWD: ALL\" > /etc/sudoers.d/99-test; chmod 440 /etc/sudoers.d/99-test'")
