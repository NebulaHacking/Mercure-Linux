# usage: mouse.py "x y [l|r|m|-] attente nom" ... : bouge, clique, capture dans /tmp/nom.png
import os,sys,time,struct,fcntl,subprocess as S,glob
# La session la plus récente, bureau ou écran de connexion
h=max(glob.glob('/run/user/*/hypr/*'),key=os.path.getmtime); run=h.split('/hypr/')[0]
env=dict(os.environ,XDG_RUNTIME_DIR=run,WAYLAND_DISPLAY=os.path.basename(sorted(g for g in glob.glob(run+'/wayland-*') if not g.endswith('.lock'))[-1]),HYPRLAND_INSTANCE_SIGNATURE=os.path.basename(h))
fd=os.open('/dev/uinput',os.O_WRONLY)
for req,v in ((0x40045564,1),(0x40045564,2),(0x40045565,0x110),(0x40045565,0x111),(0x40045565,0x112),(0x40045566,0),(0x40045566,1)): fcntl.ioctl(fd,req,v)
os.write(fd,struct.pack('80sHHHHi',b'mercure-test',3,1,1,1,0)+b'\0'*(64*4*4)); fcntl.ioctl(fd,0x5501); time.sleep(1.2)
def ev(t,c,v): os.write(fd,struct.pack('llHHi',0,0,t,c,v))
def syn(): ev(0,0,0)
def pos(): 
    a=S.run(['hyprctl','cursorpos'],env=env,capture_output=True,text=True).stdout.replace(',',' ').split(); return int(a[0]),int(a[1])
def go(x,y):
    for _ in range(40):
        a,b=pos(); dx,dy=x-a,y-b
        if abs(dx)<3 and abs(dy)<3: break
        f=lambda d:(max(-60,min(60,int(d*.6))) or (d>0)-(d<0))
        ev(2,0,f(dx)); ev(2,1,f(dy)); syn(); time.sleep(.02)
for a in sys.argv[1:]:
    x,y,b,w,n=a.split(); go(int(x),int(y))
    if b!='-':
        c={'l':0x110,'r':0x111,'m':0x112}[b]; time.sleep(.15); ev(1,c,1); syn(); time.sleep(.06); ev(1,c,0); syn()
    time.sleep(float(w))
    if n!='-': S.run(['grim','-s','1','-c',f'/tmp/{n}.png'],env=env); print(n,pos(),S.run("hyprctl clients | grep -E 'class:' | tr -d '\\n'",shell=True,env=env,capture_output=True,text=True).stdout)
