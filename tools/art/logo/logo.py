"""Le logo du propriétaire (breakout.jpg) : version détourée pour les menus, icône du jeu et images de l'installateur.  python3 tools/art/logo/logo.py"""
import os,numpy as np
from PIL import Image,ImageFilter
from scipy import ndimage as nd
D=os.path.dirname(os.path.abspath(__file__)); G=os.path.join(D,'../../../godot/'); I=os.path.join(D,'../../installateur/'); os.makedirs(I,exist_ok=True)
im=Image.open(D+'/breakout.jpg').convert('RGB'); a=np.asarray(im).astype(int); noir=nd.uniform_filter(a.max(2).astype(float),5)<5.5; l,_=nd.label(noir); fond=l==l[3,3]; fond=nd.binary_dilation(nd.binary_opening(fond,iterations=4),iterations=4)
f,n=nd.label(~fond); t=nd.sum(~fond,f,range(1,n+1)); y0=np.where((a.max(2)>40).sum(1)>8)[0][0]; f[:y0+60][a.max(2)[:y0+60]<22]=0; garde=np.isin(f,[i+1 for i,x in enumerate(t) if x>250]); al=Image.fromarray((garde*255).astype('uint8')).filter(ImageFilter.GaussianBlur(1.3)); r=im.convert('RGBA'); r.putalpha(al)
b=al.point(lambda v:255 if v>40 else 0).getbbox(); m=max(b[2]-b[0],b[3]-b[1])//2+6; c=((b[0]+b[2])//2,(b[1]+b[3])//2); r=r.crop((c[0]-m,c[1]-m,c[0]+m,c[1]+m)); print(r.size)
r.resize((900,900),Image.LANCZOS).save(G+'assets/ui/logo.webp',quality=92); r.resize((512,512),Image.LANCZOS).save(G+'icone.png')
T=[256,128,64,48,32,16]; L=[]
for s in T:
    x=r.resize((s,s),Image.LANCZOS)
    if s<=48: x=x.filter(ImageFilter.UnsharpMask(1.0,90,0))   # petites tailles : plus net
    L.append(x)
L[0].save(G+'icone.ico',sizes=[(s,s) for s in T],append_images=L[1:]); L[0].save(I+'icone.ico',sizes=[(s,s) for s in T],append_images=L[1:])
def bande(w,h,k): x=Image.new('RGB',(w,h),(0,0,0)); y=r.resize((k,k),Image.LANCZOS); x.paste(y,((w-k)//2,(h-k)//2),y); return x
bande(328,628,316).save(I+'cote.bmp'); bande(300,114,110).save(I+'haut.bmp')
