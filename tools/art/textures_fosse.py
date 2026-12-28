"""Matières de la Fosse et des lieux bruts, d'après Poly Haven (CC0) : béton banché, sol usé, contreplaqué, tôle rouillée, tôle à relief, brique usée, dalles de caoutchouc ; et le grillage de la cage.
python3 tools/art/textures_fosse.py (images 1k dans /tmp/pt/<nom>_{c,n,r}.jpg)"""
import numpy as np
from PIL import Image, ImageDraw
O='godot/assets/tex/'
for n,s in {"banche":"concrete_wall_008","sol_use":"concrete_floor_worn_001","contreplaque":"plywood","rouille":"rusty_metal_02","tole_relief":"metal_plate","brique_usee":"worn_brick_wall","caoutchouc":"rubber_tiles","peinture_usee":"green_metal_rust"}.items():
    for k,f in (("c",""),("n","_n"),("r","_r")):
        x=Image.open(f'/tmp/pt/{s}_{k}.jpg').convert('RGB')
        if k=="c" and n in ("tole_relief","peinture_usee","banche"): x=Image.blend(x,x.convert('L').convert('RGB'),{"tole_relief":.75,"peinture_usee":1,"banche":.6}[n]); x=x.point(lambda v:min(255,int(v*{"tole_relief":2.0,"peinture_usee":2.2,"banche":1.1}[n])))
        if n=='banche' and k=='c': x=Image.fromarray((lambda a:np.clip((a-a.mean())*2.6+150,0,255).astype('u1'))(np.asarray(x).astype(float)))
        x.resize((512,512) if k=="r" else (1024,1024),3).save(f'{O}{n}{f}.webp',quality=82)
# grillage en losanges : fil gainé de noir, une maille par image, 4 x 4 mailles
N=1024; im=Image.new('RGBA',(N,N),(20,20,22,0)); no=Image.new('RGB',(N,N),(128,128,255)); d=ImageDraw.Draw(im); e=ImageDraw.Draw(no); p=N//4
for i in range(-5,10):
    for s in (1,-1):
        a=(i*p,0) if s>0 else (i*p,N); z=(i*p+N,N) if s>0 else (i*p+N,0)
        for w,c,q in ((26,(16,16,18,255),(128+s*70,128-70,200)),(16,(38,38,42,255),(128,128,255)),(6,(92,92,98,255),(128-s*40,128+40,240))): d.line((a,z),fill=c,width=w); e.line((a,z),fill=q,width=w)
im.save(O+'grille_cage.webp',quality=90,exact=True); no.save(O+'grille_cage_n.webp',quality=90)
# la toile de la cage (2048) : tissu, coutures, nom imprimé, vieilles taches brunes ; et les affiches de combat
import numpy as np
from PIL import ImageFont, ImageFilter
from scipy.ndimage import gaussian_filter as G
R=np.random.default_rng(9); N=2048; POL='/tmp/pt/barlow.ttf'; F=lambda t:ImageFont.truetype(POL,t)   # la police du jeu (assets/polices, convertie par fontTools)
def br(s): a=G(R.standard_normal((N//4,N//4)),s,mode='wrap'); a=np.asarray(Image.fromarray(((a-a.min())/np.ptp(a)*255).astype('u1')).resize((N,N),3)).astype(float)/255; return a-a.mean()
y,x=np.mgrid[:N,:N]; tr=((x%4<2)^(y%4<2))*.05-.025; gr=br(3)*.18+br(22)*.35+br(60)*.4
base=.60+tr*.6+gr*.45; C=np.dstack([base*1.0,base*.97,base*.90])
enc=Image.new('L',(N,N),0); d=ImageDraw.Draw(enc)
d.ellipse((N*.5-560,N*.5-560,N*.5+560,N*.5+560),outline=255,width=22); d.ellipse((N*.5-520,N*.5-520,N*.5+520,N*.5+520),outline=255,width=6)
f=F(330); d.text((N/2,N/2-40),'LA FOSSE',font=f,fill=255,anchor='mm'); d.text((N/2,N/2+170),'UN SEUL RESSORT',font=F(105),fill=255,anchor='mm')
for s in(-1,1): d.rectangle((N/2+s*380-70,N/2-250,N/2+s*380+70,N/2-238),fill=255)
use=np.clip(.92+br(1.2)*1.8+br(8)*1.6,0,1); a=np.asarray(enc).astype(float)[...,None]/255*use[...,None]; C=C*(1-a)+np.array([.36,.05,.045])*a
for q in(.27,.5,.73): C*=1-(.16*np.exp(-((x/N-q)*N/3)**2))[...,None]
T=np.zeros((N,N)); nz=br(5)*1.4+br(1.5)*.5
for _ in range(60):
    r=R.random()**2.4*150+10; cx,cy=R.uniform(.16,.84,2)*N; x0,x1,y0,y1=[int(np.clip(v,0,N)) for v in(cx-2*r,cx+2*r,cy-2*r,cy+2*r)]; e=np.hypot(x[y0:y1,x0:x1]-cx,y[y0:y1,x0:x1]-cy)/r+nz[y0:y1,x0:x1]*1.3
    T[y0:y1,x0:x1]=np.maximum(T[y0:y1,x0:x1],R.uniform(.25,.75)*np.clip((1-e)/.18,0,1)*(.70+.30*np.clip((e-.4)/.5,0,1)))
T=G(T,1.2)[...,None]; C=C*(1-T*.86)+np.array([.205,.052,.034])*T*.86
Image.fromarray((np.clip(C,0,1)*255).astype('u1')).save(O+'toile_cage.webp',quality=86)
# affiches : six, 3 x 2, papier jauni, encre rouge et noire, plis
W,H=2048,2048; A=Image.new('RGB',(W,H)); LI=[('LE BOUCHER','L’ENCLUME'),('KID NARCISSE','DOBERMANN'),('LE NOTAIRE','MAMMOUTH'),('RASOIR','LE GRAND JO'),('CAÏMAN','L’ORPHELIN'),('LE CURÉ','DYNAMITE')]
for i,(p,q) in enumerate(LI):
    w,h=W//3,H//2; fo=i%2; P=Image.new('RGB',(w,h),(214,200,170) if not fo else (26,22,21)); d=ImageDraw.Draw(P); en=(30,24,22) if not fo else (222,208,178); ro=(158,24,18)
    d.rectangle((26,26,w-26,h-26),outline=en,width=6); d.rectangle((44,44,w-44,220),fill=ro); d.text((w/2,132),'LA FOSSE',font=F(150),fill=(238,226,200),anchor='mm')
    d.text((w/2,275),'CE SOIR · 22 H',font=F(64),fill=en,anchor='mm')
    for t,yy,c in((p,440,en),(q,740,en)):
        s=170
        while d.textlength(t,font=F(s))>w-110: s-=4
        d.text((w/2,yy),t,font=F(s),fill=c,anchor='mm')
    d.ellipse((w/2-70,520,w/2+70,660),fill=ro); d.text((w/2,592),'VS',font=F(96),fill=(238,226,200),anchor='mm'); d.text((w/2,880),'UN SEUL RESSORT',font=F(74),fill=ro,anchor='mm'); d.text((w/2,955),'ENTRÉE 200 € · PARIS SUR PLACE',font=F(38),fill=en,anchor='mm')
    a=np.asarray(P).astype(float); g=G(R.standard_normal((h,w)),1.0); g2=G(R.standard_normal((h,w)),14); g2/=g2.std(); a=a*(1+.10*g2[...,None]*.5+.10*g[...,None])
    for k in(h//3,2*h//3): a[k-2:k+1]*=.8; a[k+1:k+3]*=1.12
    A.paste(Image.fromarray(a.clip(0,255).astype('u1')),(i%3*w,i//3*h))
A.save(O+'affiches_fosse.webp',quality=86)
