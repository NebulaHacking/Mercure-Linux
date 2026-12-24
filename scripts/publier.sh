#!/usr/bin/env bash
# Publie la version actuelle : pousse main et un tag, GitHub construit le paquet et la release. À lancer dans Git Bash.
set -euo pipefail
cd "$(dirname "$0")/.."
[ -z "$(git status --porcelain)" ] || { echo "Des changements ne sont pas enregistrés dans git." >&2; exit 1; }
[ "$(git branch --show-current)" = main ] || { echo "Publie depuis la branche main." >&2; exit 1; }
tag="v$(date +%Y.%m.%d.%H%M)"
git push origin main
git tag "$tag"; git push origin "$tag"
echo "Version $tag envoyée. Suivi : https://github.com/NebulaHacking/Mercure-Linux/actions"
