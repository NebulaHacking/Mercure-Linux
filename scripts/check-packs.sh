#!/usr/bin/env bash
# Contrôle les packs dans mercure-build : chaque composant existe et pacman accepte tout ensemble.
export LC_ALL=C; cd "$(dirname "$0")/.."
pacman -Sy >/dev/null 2>&1
python3 - <<'P'
import tomllib,glob,subprocess as S
tout=[]; ok=True
for f in sorted(glob.glob('profile/airootfs/usr/share/mercure/packs/*.toml')):
    p=tomllib.load(open(f,'rb')); n=f.split('/')[-1][:-5]
    for i,k in p['composants'].items():
        q=k['paquets']+k.get('selon_carte',{}).get('autre',[]); tout+=q
        r=S.run(['pacman','-Sp','--noconfirm','--needed','--print-format','%n %s',*q],capture_output=True,text=True)
        s=sum(int(l.split()[1]) for l in r.stdout.splitlines() if l.split()[-1].isdigit())
        print(f"{'ok ' if not r.returncode else 'NON'} {n:7}{i:14}{s/1e6:7.0f} Mo {r.stderr.strip()[:300]}"); ok&=not r.returncode
r=S.run(['pacman','-Sp','--noconfirm','--needed','--print-format','%n %s',*tout],capture_output=True,text=True)
print('TOUT ENSEMBLE', 'ok' if not r.returncode else r.stderr, round(sum(int(l.split()[1]) for l in r.stdout.splitlines() if l.split()[-1].isdigit())/1e9,1),'Go')
P
