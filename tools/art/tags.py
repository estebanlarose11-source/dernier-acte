#!/usr/bin/env python3
# Les tags à la bombe du hangar techno : pochoirs, coulures, grain de peinture -> godot/assets/ville/tex/tags.webp (transparent). Dessins : ceux des t-shirts (assets/ui). python3 tools/art/tags.py
import os,io,subprocess,tempfile,numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
G=os.path.dirname(os.path.abspath(__file__))+'/../../godot/assets/'; W,H=2048,1024; R=np.random.RandomState(7)
def svg(n,t):
    f=next(os.path.join(d,n+'.svg') for d,_,L in os.walk(G) if n+'.svg' in L); z=tempfile.mktemp('.png'); h=f'<style>*{{margin:0}}svg{{width:{t}px;height:{t}px}}</style>'+open(f).read()
    js="const{chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:%d,height:%d}});await p.setContent(process.argv[1]);await p.screenshot({path:process.argv[2],omitBackground:true});await b.close()})()"%(t,t)
    subprocess.run(['node','-e',js,h,z],check=True); return Image.open(z).convert('RGBA').split()[3]
def bombe(masque,c,coule=8):                 # bords flous, grain, coulures sous les pleins
    a=np.asarray(masque.filter(ImageFilter.GaussianBlur(2.2)),float)/255; h=np.asarray(masque.filter(ImageFilter.GaussianBlur(22)),float)/255; gr=np.asarray(Image.fromarray((R.rand(H//2,W//2)*255).astype('uint8')).resize((W,H),3),float)/255
    m=a*(.80+.2*gr)+(R.rand(H,W)<h*.16)*.6*(1-a); ys,xs=np.where(a>.9)
    for _ in range(coule if len(xs) else 0):
        i=R.randint(len(xs)); x=xs[i]; col=np.where(a[:,x]>.9)[0]; y=col.max(); L=R.randint(40,170); w=R.randint(2,5)
        for k in range(L):
            if y+k<H: m[y+k,max(0,x-w):x+w]=np.maximum(m[y+k,max(0,x-w):x+w],.85*(1-(k/L)**4))
    m=np.clip(m,0,1); return np.dstack([np.full((H,W,3),c,float),m])
def dessus(o,q): a=q[...,3:]; o[...,:3]=q[...,:3]*a+o[...,:3]*(1-a); o[...,3:]=a+o[...,3:]*(1-a)
def place(m,x,y,r=0): o=Image.new('L',(W,H)); m=m.rotate(r,expand=True,resample=3); o.paste(m,(x,y)); return o
def mot(t,h,f='barlow-semi-condensed-latin-700-normal.woff2',ep=0): F=ImageFont.truetype(G+'polices/'+f,h); x=F.getbbox(t,stroke_width=ep); m=Image.new('L',(x[2]-x[0]+8,x[3]-x[1]+8)); ImageDraw.Draw(m).text((4-x[0],4-x[1]),t,255,F,stroke_width=ep,stroke_fill=255); return m
o=np.zeros((H,W,4)); o[...,:3]=128
dessus(o,bombe(place(mot('HANGAR',345,ep=22),560,350,4),(18,18,22),14)); dessus(o,bombe(place(mot('HANGAR',345),580,368,4),(60,235,110),9))
dessus(o,bombe(place(svg('crane',470),40,330,-6),(235,235,228),12)); dessus(o,bombe(place(svg('couronne',250),150,120,-6),(240,190,40),5)); dessus(o,bombe(place(svg('flamme',300),1700,150,8),(255,95,35),6))
dessus(o,bombe(place(mot('200 BPM',150),1180,770,3),(190,90,255),5)); dessus(o,bombe(place(mot('ON NE DORT PAS',92),620,190,4),(235,235,228),3))
o[...,3]*=.93*255; Image.fromarray(np.clip(o,0,255).astype('uint8')).save(G+'ville/tex/tags.webp',quality=88); print('tags',os.path.getsize(G+'ville/tex/tags.webp'))
