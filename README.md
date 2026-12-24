# Mercure Linux

Un système basé sur Arch Linux : Hyprland, un bureau maison en Quickshell et des tool packs à installer selon ses besoins.

En développement. L'installateur n'est pas encore testé : ne l'utilise pas sur un vrai disque.

| Dossier | Contenu |
|---|---|
| `profile` | La recette de l'ISO : paquets, réglages, bureau, installateur |
| `pkgs` | Les paquets construits pour Mercure (Calamares) |
| `scripts` | Construction de l'ISO et tests dans VirtualBox |

## Construire l'ISO

Dans un environnement Arch avec `archiso`, en root :

```sh
bash scripts/build-pkgs.sh   # une fois, puis à chaque changement dans pkgs
bash scripts/build-iso.sh    # l'ISO arrive dans iso/
```
