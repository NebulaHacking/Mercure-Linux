#!/usr/bin/env python3
"""Dessine les icônes du menu rEFInd dans profile/airootfs/usr/share/mercure/demarrage.
À lancer dans "mercure-build" quand un système est ajouté. Logos : thème Papirus (GPL-3.0), Mercure : le nôtre.
Le nom est dessiné dans l'icône, car rEFInd n'affiche ni accents ni noms lisibles."""
import io, subprocess, sys
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

racine = Path(__file__).resolve().parent.parent
logos = Path(sys.argv[1])            # dossier …/Papirus/64x64/apps
sortie = racine / "profile/airootfs/usr/share/mercure/demarrage"
police = subprocess.run(["fc-match", "-f", "%{file}", "Inter:medium"], capture_output=True, text=True).stdout
C, T, Y, L = 256, 184, 8, 108       # image, tuile, haut de la tuile, taille du logo
CLAIR = (232, 237, 235)

SYSTEMES = {   # nom de rEFInd (le dossier sur la partition EFI) : (logo, nom affiché)
    "win8": ("windows", "Windows"), "win": ("windows", "Windows"), "kali": ("kali-linux", "Kali Linux"),
    "ubuntu": ("ubuntu", "Ubuntu"), "debian": ("debian", "Debian"), "fedora": ("fedora", "Fedora"),
    "arch": ("archlinux", "Arch Linux"), "manjaro": ("manjaro", "Manjaro"), "linuxmint": ("linux-mint", "Linux Mint"),
    "opensuse": ("opensuse", "openSUSE"), "endeavouros": ("endeavouros", "EndeavourOS"), "pop": ("pop-os", "Pop!_OS"),
    "parrot": ("parrot", "Parrot"), "zorin": ("zorin", "Zorin OS"), "nixos": ("nixos", "NixOS"), "void": ("void", "Void"),
    "redhat": ("rhel", "Red Hat"), "mac": ("mac", "macOS"), "blackarch": ("blackarch", "BlackArch"),
}


def svg(chemin, taille):
    return Image.open(io.BytesIO(subprocess.run(["rsvg-convert", "-w", str(taille), "-h", str(taille), str(chemin)],
                                                capture_output=True, check=True).stdout)).convert("RGBA")


def cadre(im, taille):
    """Rogne le vide puis met à la même taille : tous les logos ont le même poids visuel."""
    im = im.crop(im.getchannel("A").point(lambda a: 255 * (a > 40)).getbbox())
    e = taille / max(im.size)
    return im.resize((round(im.width * e), round(im.height * e)), Image.LANCZOS)


def tuile():
    g = 4; n = T * g
    masque = Image.new("L", (n, n)); ImageDraw.Draw(masque).rounded_rectangle((0, 0, n - 1, n - 1), 44 * g, 255)
    fond = Image.new("RGBA", (n, n))
    for y in range(n):
        k = y / n; ImageDraw.Draw(fond).line((0, y, n, y), (int(34 - 14 * k), int(45 - 18 * k), int(46 - 18 * k), 225))
    ImageDraw.Draw(fond).rounded_rectangle((g, g, n - g - 1, n - g - 1), 43 * g, outline=(120, 140, 137, 255), width=g + 2)
    fond.putalpha(ImageChops.multiply(fond.getchannel("A"), masque))
    return fond.resize((T, T), Image.LANCZOS)


def icone(fichier, logo, nom):
    im = Image.new("RGBA", (C, C)); im.alpha_composite(tuile(), ((C - T) // 2, Y))
    im.alpha_composite(logo, ((C - logo.width) // 2, Y + (T - logo.height) // 2))
    f = ImageFont.truetype(police, 24)
    texte = Image.new("L", (C, C)); ImageDraw.Draw(texte).text((C / 2, Y + T + 32), nom, 255, f, anchor="mm")
    ombre = Image.new("RGBA", (C, C)); ombre.paste((8, 12, 13, 255), mask=texte.filter(ImageFilter.GaussianBlur(4)).point(lambda a: min(255, a * 2)))
    im.alpha_composite(ombre); im.alpha_composite(Image.merge("RGBA", [Image.new("L", (C, C), v) for v in CLAIR] + [texte]))
    im.save(fichier, optimize=True)


def traits(dessin, taille=L):
    s = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><g fill="none" stroke="#c4ddd6" stroke-width="4.4" '
         f'stroke-linecap="round" stroke-linejoin="round">{dessin}</g></svg>')
    p = Path("/var/tmp/trait.svg"); p.write_text(s)
    return cadre(svg(p, 512), taille)


ic = sortie / "icons"; ic.mkdir(parents=True, exist_ok=True)
for cle, (logo, nom) in SYSTEMES.items():
    f = logos / f"distributor-logo-{logo}.svg"
    if not f.exists(): sys.exit(f"logo absent : {f}")
    icone(ic / f"os_{cle}.png", cadre(svg(f, 512), L), nom)
icone(ic / "os_mercure.png", traits('<path d="M20 6a12 12 0 0 0 24 0"/><circle cx="32" cy="29" r="11"/><path d="M32 40v18M23 49h18"/>', 124), "Mercure Linux")
icone(ic / "os_retour.png", traits('<path d="M12 14v14h14"/><path d="M13 27a21 21 0 1 1-1 11"/><path d="M32 22v12l8 5"/>', 100), "Revenir en arrière")
icone(ic / "os_linux.png", traits('<rect x="6" y="10" width="52" height="44" rx="7"/><path d="M17 25l8 7-8 7M32 40h13"/>', 100), "Linux")
icone(ic / "os_unknown.png", traits('<rect x="6" y="12" width="52" height="40" rx="7"/><path d="M6 38h52M46 45h2"/>', 100), "Autre système")

def petit(fichier, dessin, taille=48, marge=6):
    im = Image.new("RGBA", (taille, taille)); d = traits(dessin, taille - 2 * marge)
    im.alpha_composite(d, ((taille - d.width) // 2, (taille - d.height) // 2)); im.save(ic / fichier, optimize=True)


petit("func_firmware.png", '<rect x="16" y="16" width="32" height="32" rx="5"/><path d="M24 6v10M40 6v10M24 48v10M40 48v10M6 24h10M6 40h10M48 24h10M48 40h10"/>')
petit("func_shutdown.png", '<path d="M32 6v24M18 15a22 22 0 1 0 28 0"/>')
petit("arrow_left.png", '<path d="M40 8L18 32l22 24"/>', marge=9)
petit("arrow_right.png", '<path d="M24 8l22 24-22 24"/>', marge=9)
# rEFInd met une petite image sur certaines icônes même quand on lui demande de les cacher
for v in ("internal", "external", "optical", "net", "efi"):
    Image.new("RGBA", (32, 32)).save(ic / f"vol_{v}.png", optimize=True)
# rEFInd lit mal notre JPEG : le fond est en PNG, petit car il est flou
Image.open(racine / "profile/airootfs/usr/share/mercure/wallpapers/brume-floue.jpg").convert("RGB").resize((960, 540), Image.LANCZOS).save(sortie / "fond.png", optimize=True)

S = 288   # halo de la sélection
halo = Image.new("L", (S * 2, S * 2)); x = (S * 2 - T * 2) // 2 - 12
y0 = 2 * ((S - C) // 2 + Y) - 12
ImageDraw.Draw(halo).rounded_rectangle((x, y0, x + T * 2 + 24, y0 + T * 2 + 24), 100, 255)
flou = halo.filter(ImageFilter.GaussianBlur(18)).point(lambda a: int(a * .5)); plein = halo.point(lambda a: int(a * .85))
sel = Image.new("RGBA", (S * 2, S * 2), (169, 200, 192, 0)); sel.putalpha(ImageChops.lighter(flou, plein))
sel.resize((S, S), Image.LANCZOS).save(sortie / "selection-grande.png", optimize=True)
p = Image.new("RGBA", (64 * 4, 64 * 4)); ImageDraw.Draw(p).rounded_rectangle((0, 0, 255, 255), 64, (169, 200, 192, 90))
p.resize((64, 64), Image.LANCZOS).save(sortie / "selection-petite.png", optimize=True)

# Cartes de la page « Démarrage » de l'installateur : sans tuile, la carte en fait office
marque = racine / "profile/airootfs/etc/calamares/branding/mercure"
for f, d in (("menu-mercure.png", '<path d="M20 6a12 12 0 0 0 24 0"/><circle cx="32" cy="29" r="11"/><path d="M32 40v18M23 49h18"/>'),
             ("menu-actuel.png", '<rect x="6" y="10" width="52" height="44" rx="7"/><path d="M17 24h30M17 33h30M17 42h18"/>')):
    im = Image.new("RGBA", (144, 144)); d = traits(d, 120); im.alpha_composite(d, ((144 - d.width) // 2, (144 - d.height) // 2)); im.save(marque / f, optimize=True)

# Aperçu, pour vérifier à l'œil
apercu = Image.open(racine / "profile/airootfs/usr/share/mercure/wallpapers/brume-floue.jpg").convert("RGBA").resize((1920, 1080))
tous = sorted(ic.glob("os_*.png"))
apercu.alpha_composite(Image.open(sortie / "selection-grande.png"), (60 - 16, 30 - 16))
for i, f in enumerate(tous): apercu.alpha_composite(Image.open(f), (60 + i % 7 * 262, 30 + i // 7 * 262))
apercu.convert("RGB").save(racine / "build/apercu.png")
print(len(tous), "icônes,", sum(f.stat().st_size for f in tous) // 1024, "Kio")
