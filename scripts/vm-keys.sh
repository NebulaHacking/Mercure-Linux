V="/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"; vm="${VM:-Mercure Tests}"
shot(){ "$V" controlvm "$vm" screenshotpng "G:/Mercure Linux/build/$1.png"; }
k(){ "$V" controlvm "$vm" keyboardputscancode $@; }
super(){ k e0 5b $1 $2 e0 db; }
sheet(){ python - "$@" <<'P'
import sys
from PIL import Image
n=sys.argv[2:]; ims=[Image.open(f'G:/Mercure Linux/build/{i}.png').convert('RGB').resize((1200,675)) for i in n]
o=Image.new('RGB',(2400,675*((len(ims)+1)//2)))
for i,m in enumerate(ims): o.paste(m,((i%2)*1200,(i//2)*675))
o.save(f'G:/Mercure Linux/build/{sys.argv[1]}.png')
P
}
