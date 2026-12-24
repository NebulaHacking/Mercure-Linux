# Mercure Linux

Un système basé sur Arch Linux, avec son propre bureau « verre sombre et brume », des packs d'outils à la carte et un retour en arrière depuis le menu de démarrage. En français, utilisable entièrement à la souris.

![Le bureau de Mercure](docs/bureau.jpg)

> **En développement.** L'installateur a été testé dans VirtualBox avec un faux disque Windows, pas encore sur un vrai PC ni avec un vrai Windows. Ne l'utilise pas sur un disque dont les données ne sont pas sauvegardées.

## Ce qu'il contient

- **Le bureau :** Hyprland, avec une barre, un dock, un lanceur, des notifications, un panneau de réglages, un écran de connexion et un verrouillage écrits pour Mercure en Quickshell.
- **Mercure Hub :** une app pour installer les packs d'outils, morceau par morceau. La commande `mercure` fait la même chose dans un terminal.
- **Le retour en arrière :** un instantané Btrfs est pris avant chaque opération sur les paquets. Si une mise à jour se passe mal, on redémarre sur l'état d'avant, puis on le restaure. Les fichiers personnels ne bougent pas.
- **Le dual boot :** l'installateur peut prendre un disque entier ou réduire une partition existante. Windows apparaît dans le menu de démarrage.
- **La sécurité :** pare-feu actif, chiffrement du disque en case à cocher.
- **Un noyau de secours :** le noyau LTS reste dans le menu.

| Mercure Hub | Installateur |
|---|---|
| ![Mercure Hub](docs/hub.jpg) | ![Installateur](docs/installateur.jpg) |

## Les packs

| Pack | Exemples |
|---|---|
| Développement | Code et Zed, Node.js, Python, Rust, Go, Java, C et C++, Podman, bases de données, Android |
| Cybersécurité | Nmap, Wireshark, ZAP, Ghidra, Hashcat, Metasploit, Volatility, Lynis |
| Bureautique | LibreOffice, Thunderbird, Obsidian, PDF, imprimantes |
| Gaming et création | Steam, Lutris, Prism Launcher, Blender, Krita, GIMP, Kdenlive, OBS Studio |

Le pack Cybersécurité est à utiliser sur tes propres systèmes, ou avec un accord écrit.

## Mettre à jour

```sh
mercure maj
```

Cette commande met à jour Arch, Mercure et les packs installés. `sudo pacman -Syu` met à jour Arch et Mercure. Les nouveautés de Mercure viennent des [releases](https://github.com/NebulaHacking/Mercure-Linux/releases) de ce dépôt, sous la forme du paquet `mercure-systeme`.

## La commande `mercure`

| Commande | Effet |
|---|---|
| `mercure liste` | Affiche les packs |
| `mercure infos dev` | Détaille un pack |
| `mercure installer dev` | Installe un pack ou certains de ses composants |
| `mercure retirer dev` | Le retire |
| `mercure maj` | Met tout à jour |
| `mercure restaurer` | Revient à un instantané du système |

## Quelques raccourcis

| Touches | Action |
|---|---|
| Super + Espace | Lanceur d'applications |
| Super + Entrée | Terminal |
| Super + M | Mercure Hub |
| Super + N | Panneau : son, réseau, notifications, arrêt |
| Super + F | Rendre la fenêtre flottante |
| Super + L | Verrouiller |

## Construire l'ISO

Dans un environnement Arch avec `archiso`, en root :

```sh
bash scripts/build-pkgs.sh   # une fois, puis à chaque changement dans pkgs/calamares
bash scripts/build-iso.sh    # l'ISO arrive dans iso/
```

| Dossier | Contenu |
|---|---|
| `profile` | La recette de l'ISO : paquets, réglages, bureau, installateur |
| `pkgs` | Nos paquets : `systeme` (tout Mercure) et `calamares` (l'installateur) |
| `scripts` | Construction, publication et tests dans VirtualBox |

Pour publier une version : `bash scripts/publier.sh`. GitHub construit alors le paquet et crée la release.

## La suite

- Un menu de démarrage graphique avec rEFInd et de grandes icônes par système
- L'installation sur une clé USB
- L'installation à côté d'un autre Linux, et le triple boot
- Les essais sur un vrai PC, puis Secure Boot
